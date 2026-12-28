class DosingsController < ApplicationController
  include ActionView::RecordIdentifier

  limit_password_attempts only: :create, unless: :unlocked?
  before_action :require_unlock, only: :create

  def index
    @pet = Pet.find_by!(slug: params[:pet_id])
    @dosed = @pet.dosings.any?(&:created_today?)
    @today_dosing = @pet.dosings.created_today.first if @dosed

    @last_dosing_side =
      if @today_dosing.present?
        @today_dosing.side
      else
        @pet.dosings.any?
        @pet.dosings.last&.side
      end

    @dosing_side = @last_dosing_side == "left" ? :right : :left

    show_demo if params[:demo] && !@dosed
  end

  def create
    @pet = Pet.friendly.find(params[:pet_id])

    @dosing = @pet.dosings.new(dosing_attributes)

    # A refused duplicate (say, from a stale screen) lands on the same page, which shows the earlier dose.
    notify_other_devices if @dosing.save
    # The modal submits the whole page rather than the card, so reload all of it.
    redirect_to params[:password] ? root_path : pet_dosings_path(@pet), status: :see_other
  end

  private

  # A locked device sends the password along with its dose, so one tap on the modal does both.
  def require_unlock
    return if unlocked?

    if !params.key?(:password)
      # Only a stale screen posts without one, so show it the current screen.
      redirect_to pet_dosings_path(params[:pet_id]), status: :see_other
    elsif correct_password?
      unlock_device
    else
      show_password_error "Wrong password"
    end
  end

  # Shows the screen as it would look after dosing, without saving or notifying anything.
  def show_demo
    @demo = @dosed = true
    @last_dosing_side = (@dosing_side.to_s if @last_dosing_side.present?)
    @today_dosing = Dosing.new(created_at: Time.current)
  end

  # Names who is left too, in case this replaces a reminder still waiting to reach a phone.
  def notify_other_devices
    remaining = Pet.not_dosed_today.order(:name).pluck(:name)

    PushSubscription.broadcast(
      title: "#{@pet.name} was dosed",
      body: [
        @dosing.side && "#{@dosing.side.capitalize} ear.",
        remaining.any? && "Still to dose: #{remaining.to_sentence}."
      ].select(&:present?).join(" ").presence,
      except_endpoint: cookies[:push_endpoint]
    )
  end

  def dosing_attributes
    params.require(:dosing).permit(:side)
  end
end
