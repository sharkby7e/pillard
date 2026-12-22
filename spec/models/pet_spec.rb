require 'rails_helper'

RSpec.describe Pet, type: :model do
  it "has a valid factory" do
    expect(create(:pet)).to be_valid
  end

  describe ".not_dosed_today" do
    it "returns pets without a dosing today" do
      basil = create(:pet, name: "Basil")
      finch = create(:pet, name: "Finch")
      create(:dosing, pet: basil)
      create(:dosing, pet: finch, created_at: 1.day.ago)

      expect(Pet.not_dosed_today).to eq [ finch ]
    end
  end

  describe "#recent_days" do
    it "says which of the last 7 days had a dose, oldest first" do
      basil = create(:pet, name: "Basil")
      create(:dosing, pet: basil)
      create(:dosing, pet: basil, created_at: 6.days.ago.beginning_of_day)
      create(:dosing, pet: basil, created_at: 7.days.ago.end_of_day)
      create(:dosing, pet: create(:pet, name: "Finch"), created_at: 1.day.ago)

      expect(basil.recent_days.keys).to eq (6.days.ago.to_date..Date.current).to_a
      expect(basil.recent_days.values).to eq [ true, false, false, false, false, false, true ]
    end

    it "uses the app's time zone for late-evening doses" do
      basil = create(:pet, name: "Basil")
      create(:dosing, pet: basil, created_at: 2.days.ago.change(hour: 23, min: 30))

      expect(basil.recent_days.select { |_, dosed| dosed }.keys).to eq [ 2.days.ago.to_date ]
    end
  end
end
