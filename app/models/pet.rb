class Pet < ApplicationRecord
  extend FriendlyId
  friendly_id :name, use: :slugged

  has_many :dosings

  scope :not_dosed_today, -> { where.not(id: Dosing.created_today.select(:pet_id)) }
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
