class PushSubscriptionsController < ApplicationController
  before_action -> { head :unauthorized unless unlocked? }, only: :create

  def create
    subscription = PushSubscription.find_or_initialize_by(endpoint: params[:endpoint])
    subscription.assign_attributes(
      p256dh_key: params.dig(:keys, :p256dh),
      auth_key: params.dig(:keys, :auth),
      user_agent: request.user_agent
    )

    if subscription.save
      head :created
    else
      head :unprocessable_content
    end
  end

  def destroy
    PushSubscription.where(endpoint: params[:endpoint]).destroy_all
    head :no_content
  end
end
