class PushNotificationJob < ApplicationJob
  queue_as :default

  def perform(subscription_id, title:, body:, path:)
    PushSubscription.find_by(id: subscription_id)&.deliver(title: title, body: body, path: path)
  end
end
