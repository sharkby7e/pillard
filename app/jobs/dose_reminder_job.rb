class DoseReminderJob < ApplicationJob
  queue_as :default

  # One notification naming every undosed pet: the push service may keep only one message for an
  # unreachable phone, so separate ones per pet can get lost.
  def perform(followup: false)
    names = Pet.not_dosed_today.order(:name).pluck(:name)
    return if names.empty?

    verb = names.one? ? "hasn't" : "haven't"

    PushSubscription.broadcast(
      title: "#{names.to_sentence} #{"still " if followup}#{verb} been dosed today",
      body: "Tap to log a dose"
    )
  end
end
