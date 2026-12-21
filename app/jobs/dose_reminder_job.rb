class DoseReminderJob < ApplicationJob
  queue_as :default

  def perform(followup = false)
    Pet.not_dosed_today.order(:name).each do |pet|
      PushSubscription.broadcast(
        title: "#{pet.name} #{followup ? "still hasn't" : "hasn't"} been dosed today",
        body: "Tap to log a dose"
      )
    end
  end
end
