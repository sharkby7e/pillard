class PushSubscription < ApplicationRecord
  validates :endpoint, :p256dh_key, :auth_key, presence: true
  validates :endpoint, uniqueness: true

  def self.broadcast(title:, body:, path: nil)
    find_each do |subscription|
      PushNotificationJob.perform_later(subscription.id, title: title, body: body, path: path)
    end
  end
end
