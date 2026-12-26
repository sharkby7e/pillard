require 'rails_helper'

RSpec.describe PushSubscription, type: :model do
  include ActiveSupport::Testing::TimeHelpers

  describe ".broadcast" do
    let!(:phone) { create(:push_subscription) }
    let!(:other_phone) { create(:push_subscription) }

    it "enqueues a notification for every subscription" do
      expect {
        PushSubscription.broadcast(title: "Basil was dosed", body: "Left ear")
      }.to have_enqueued_job(PushNotificationJob).exactly(2).times
    end

    it "skips the excluded endpoint" do
      expect {
        PushSubscription.broadcast(title: "Basil was dosed", body: "Left ear", except_endpoint: phone.endpoint)
      }.to have_enqueued_job(PushNotificationJob).with(other_phone.id, title: "Basil was dosed", body: "Left ear", path: "/").once
    end
  end

  describe "#deliver" do
    let(:subscription) { create(:push_subscription) }

    # CI has no master key, so there are no real VAPID keys to read.
    before do
      allow(Rails.application.credentials).to receive(:vapid)
        .and_return({ subject: "mailto:test@example.com", public_key: "public-key", private_key: "private-key" })
    end

    it "sends the notification payload to the push service" do
      allow(WebPush).to receive(:payload_send)

      subscription.deliver(title: "Basil was dosed", body: "Left ear", path: "/")

      expect(WebPush).to have_received(:payload_send).with(hash_including(endpoint: subscription.endpoint, p256dh: "p256dh-key", auth: "auth-key")) do |args|
        expect(JSON.parse(args[:message])).to eq(
          "title" => "Basil was dosed",
          "options" => { "body" => "Left ear", "icon" => "/basil_icon.png", "data" => { "path" => "/" } }
        )
      end
    end

    it "expires the notification at midnight Eastern" do
      allow(WebPush).to receive(:payload_send)

      travel_to Time.zone.local(2026, 12, 25, 19, 0) do
        subscription.deliver(title: "Basil still hasn't been dosed today", body: nil, path: "/")
      end

      expect(WebPush).to have_received(:payload_send).with(hash_including(ttl: 5.hours.to_i - 1))
    end

    it "leaves the body out when there isn't one" do
      allow(WebPush).to receive(:payload_send)

      subscription.deliver(title: "Basil was dosed", body: nil, path: "/")

      expect(WebPush).to have_received(:payload_send) do |args|
        expect(JSON.parse(args[:message])["options"]).not_to have_key("body")
      end
    end

    it "deletes itself when the push service says it has expired" do
      response = instance_double(Net::HTTPGone, body: "", inspect: "410")
      allow(WebPush).to receive(:payload_send).and_raise(WebPush::ExpiredSubscription.new(response, "push.example.com"))

      subscription.deliver(title: "Basil was dosed", body: "Left ear", path: "/")

      expect(PushSubscription.exists?(subscription.id)).to be false
    end
  end
end
