require 'rails_helper'

RSpec.describe PushNotificationJob, type: :job do
  it "delivers to the subscription" do
    subscription = create(:push_subscription)
    allow(PushSubscription).to receive(:find_by).with(id: subscription.id).and_return(subscription)
    allow(subscription).to receive(:deliver)

    PushNotificationJob.perform_now(subscription.id, title: "Basil was dosed", body: "Left ear", path: "/")

    expect(subscription).to have_received(:deliver).with(title: "Basil was dosed", body: "Left ear", path: "/")
  end

  it "does nothing when the subscription is gone" do
    expect { PushNotificationJob.perform_now(0, title: "Basil was dosed", body: "Left ear", path: "/") }.not_to raise_error
  end
end
