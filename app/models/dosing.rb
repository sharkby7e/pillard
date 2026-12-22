class Dosing < ApplicationRecord
  belongs_to :pet

  scope :created_today, -> { where(created_at: Time.current.beginning_of_day..Time.current) }
  enum :side, [ :left, :right ]

  validate :only_one_per_day, on: :create

  def created_today?
    created_at.today?
  end

  private

  def only_one_per_day
    day = (created_at || Time.current).all_day

    errors.add(:base, "Already dosed that day") if Dosing.exists?(pet_id: pet_id, created_at: day)
  end
end

# == Schema Information
#
# Table name: dosings
#
#  id         :bigint           not null, primary key
#  side       :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  pet_id     :integer          not null
#
