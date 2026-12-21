FactoryBot.define do
  factory :push_subscription do
    sequence(:endpoint) { |n| "https://push.example.com/send/#{n}" }
    p256dh_key { "p256dh-key" }
    auth_key { "auth-key" }
  end
end
