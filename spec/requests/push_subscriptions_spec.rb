require 'rails_helper'

RSpec.describe "Push subscriptions", type: :request do
  let(:subscription_json) do
    { endpoint: "https://push.example.com/send/abc", expirationTime: nil, keys: { p256dh: "p256dh-key", auth: "auth-key" } }
  end

  describe "POST /push_subscription" do
    before { post "/unlock", params: { password: "basil" } }

    it "saves the browser's subscription" do
      post "/push_subscription", params: subscription_json, as: :json, headers: { "User-Agent" => "iPhone Safari" }

      expect(response).to have_http_status(:created)
      expect(PushSubscription.last).to have_attributes(endpoint: "https://push.example.com/send/abc", p256dh_key: "p256dh-key", auth_key: "auth-key", user_agent: "iPhone Safari")
    end

    it "updates the keys when the endpoint is already saved" do
      create(:push_subscription, endpoint: "https://push.example.com/send/abc", auth_key: "old-key")

      post "/push_subscription", params: subscription_json, as: :json

      expect(PushSubscription.count).to eq 1
      expect(PushSubscription.last.auth_key).to eq "auth-key"
    end

    it "rejects a subscription without keys" do
      post "/push_subscription", params: { endpoint: "https://push.example.com/send/abc" }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "POST /push_subscription from a locked device" do
    it "is refused" do
      post "/push_subscription", params: subscription_json, as: :json

      expect(response).to have_http_status(:unauthorized)
      expect(PushSubscription.count).to eq 0
    end
  end

  describe "DELETE /push_subscription" do
    it "removes the subscription" do
      create(:push_subscription, endpoint: "https://push.example.com/send/abc")

      delete "/push_subscription", params: { endpoint: "https://push.example.com/send/abc" }, as: :json

      expect(response).to have_http_status(:no_content)
      expect(PushSubscription.count).to eq 0
    end
  end
end
