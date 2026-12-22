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
end
