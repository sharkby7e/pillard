class Pet < ApplicationRecord
  extend FriendlyId
  friendly_id :name, use: :slugged

  has_many :dosings

  scope :not_dosed_today, -> { where.not(id: Dosing.created_today.select(:pet_id)) }

  # The last 7 days, oldest first and ending today, each paired with whether the pet was dosed.
  def recent_days
    days = (6.days.ago.to_date..Date.current).to_a
    dosed_on = dosings.where(created_at: days.first.beginning_of_day..).map { |dosing| dosing.created_at.to_date }

    days.index_with { |day| dosed_on.include?(day) }
  end
end

# == Schema Information
#
# Table name: pets
#
#  id         :bigint           not null, primary key
#  name       :string           not null
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_pets_on_slug  (slug) UNIQUE
#
