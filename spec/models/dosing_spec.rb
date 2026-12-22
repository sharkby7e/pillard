require 'rails_helper'

RSpec.describe Dosing, type: :model do
  let(:dosing) { create(:dosing) }

  it "has a valid factory" do
    expect(dosing).to be_valid
  end

  describe "one dose per day" do
    let!(:dosing) { create(:dosing) }

    it "refuses a second dose for the same pet" do
      expect(build(:dosing, pet: dosing.pet)).not_to be_valid
    end

    it "allows another pet's dose" do
      expect(build(:dosing, pet: create(:pet, name: "Finch"))).to be_valid
    end

    it "allows a dose on another day" do
      expect(build(:dosing, pet: dosing.pet, created_at: 1.day.ago)).to be_valid
    end
  end

  describe "#created_today?" do
    it "returns whethor or not the dosing was created today" do
      old_dosing = create(:dosing, created_at: 1.day.ago)
      today_dosing = create(:dosing, created_at: Time.current)

      expect(old_dosing.created_today?).to be false
      expect(today_dosing.created_today?).to be true
    end
  end
end
