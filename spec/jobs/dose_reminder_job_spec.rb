require 'rails_helper'

RSpec.describe DoseReminderJob, type: :job do
  let!(:basil) { create(:pet, name: "Basil") }
  let!(:finch) { create(:pet, name: "Finch") }

  before do
    create(:dosing, pet: finch)
    allow(PushSubscription).to receive(:broadcast)
  end

  it "reminds about each pet that hasn't been dosed today" do
    DoseReminderJob.perform_now

    expect(PushSubscription).to have_received(:broadcast).with(title: "Basil hasn't been dosed today", body: "Tap to log a dose").once
    expect(PushSubscription).to have_received(:broadcast).once
  end

  it "words the follow-up as a second reminder" do
    DoseReminderJob.perform_now(followup: true)

    expect(PushSubscription).to have_received(:broadcast).with(title: "Basil still hasn't been dosed today", body: "Tap to log a dose")
  end
end
