class PushSubscription < ApplicationRecord
  validates :endpoint, :p256dh_key, :auth_key, presence: true
  validates :endpoint, uniqueness: true

  def self.broadcast(title:, body:, path: "/", except_endpoint: nil)
    where.not(endpoint: except_endpoint).find_each do |subscription|
      PushNotificationJob.perform_later(subscription.id, title: title, body: body, path: path)
    end
  end

  # Every notification is about today, so the push service drops any it can't deliver by midnight.
  def deliver(title:, body:, path:)
    WebPush.payload_send(
      message: { title: title, options: { body: body, icon: "/basil_icon.png", data: { path: path } }.compact }.to_json,
      endpoint: endpoint,
      p256dh: p256dh_key,
      auth: auth_key,
      ttl: Time.current.seconds_until_end_of_day.to_i,
      vapid: Rails.application.credentials.vapid.slice(:subject, :public_key, :private_key)
    )
  rescue WebPush::ExpiredSubscription, WebPush::InvalidSubscription
    destroy
  end
end
# == Schema Information
#
# Table name: push_subscriptions
#
#  id         :bigint           not null, primary key
#  auth_key   :string
#  endpoint   :string
#  p256dh_key :string
#  user_agent :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_push_subscriptions_on_endpoint  (endpoint) UNIQUE
#
