require 'rails_helper'

RSpec.describe DosingsController, type: :controller do
  include ActiveSupport::Testing::TimeHelpers

  before { cookies.signed[:unlocked] = OpenSSL::HMAC.hexdigest("SHA256", Rails.application.secret_key_base, "basil") }

  describe "#index" do
    let!(:basil) { create(:pet, name: "Basil") }
    let(:finch) { create(:pet, name: "Finch") }

    it "works" do
      get :index, params: { pet_id: basil.slug }

      expect(response).to be_successful
    end

    it "shows the last 7 days as checks and x's" do
      create(:dosing, pet: basil, created_at: 1.day.ago)

      get :index, params: { pet_id: basil.slug }

      expect(response.body).to have_css("button[aria-label='Last 7 days for Basil']")
      expect(response.body).to have_css("li", text: / Dosed/, visible: :all, count: 1)
      expect(response.body).to have_css("li", text: "Not dosed", visible: :all, count: 6)
      expect(response.body).to have_css("li:last-child", text: "Today", visible: :all)
      expect(response.body).to have_css("li", text: "Today", visible: :all, count: 1)
    end

    context "there was a dosing today" do
      let!(:today_dosing) { create(:dosing, pet_id: basil.id) }

      it "simple says yes" do
        get :index, params: { pet_id: basil.slug }

        expect(response.body).to have_content "Yes"
      end

      it "says just now for the first 5 minutes, then the time" do
        dosed_at = today_dosing.created_at

        travel_to(dosed_at + 4.minutes) { get :index, params: { pet_id: basil.slug } }
        expect(response.body).to have_content(/You dosed\s+Basil\s+just now/)

        travel_to(dosed_at + 6.minutes) { get :index, params: { pet_id: basil.slug } }
        expect(response.body).to have_content(/You dosed\s+Basil\s+at #{dosed_at.strftime("%I:%M %P")}/)
      end

      it "only does dosings for the pet that you're on" do
        get :index, params: { pet_id: finch.slug }

        expect(response.body).to have_content "No"
      end
    end

    context "there was no dosing today" do
      it "says no and has a button to dose" do
        get :index, params: { pet_id: basil.slug }

        expect(response.body).to have_content "No"
        expect(response.body).to have_button "Dose Basil"
      end
    end

    context 'yesterday dosing had a side' do
      let!(:yesterday_dosing) { create(:dosing, pet_id: basil.id, side: :left, created_at: 1.day.ago) }

      it "says which side was dosed and offers the opposite side" do
        get :index, params: { pet_id: basil.slug }

        expect(response.body).to have_content "Yesterday Basil was a left-ear girl"
        expect(response.body).to have_button "Dose Basil on the right side"
      end
    end
  end

  describe "#create" do
    let!(:basil) { create(:pet, name: "Basil") }

    it "ignores a second dose on the same day" do
      create(:dosing, pet: basil)
      allow(PushSubscription).to receive(:broadcast)

      expect { post :create, params: { pet_id: basil.slug, dosing: { side: "left" } } }.not_to change(Dosing, :count)
      expect(response).to redirect_to(pet_dosings_path(basil))
      expect(PushSubscription).not_to have_received(:broadcast)
    end

    it "notifies the other subscribed devices" do
      allow(PushSubscription).to receive(:broadcast)
      cookies[:push_endpoint] = "https://push.example.com/send/this-phone"

      post :create, params: { pet_id: basil.slug, dosing: { side: "left" } }

      expect(PushSubscription).to have_received(:broadcast).with(
        title: "Basil was dosed", body: "Left ear.", except_endpoint: "https://push.example.com/send/this-phone"
      )
    end

    it "names the pets still to be dosed" do
      create(:pet, name: "Finch")
      allow(PushSubscription).to receive(:broadcast)

      post :create, params: { pet_id: basil.slug, dosing: { side: "left" } }

      expect(PushSubscription).to have_received(:broadcast).with(
        title: "Basil was dosed", body: "Left ear. Still to dose: Finch.", except_endpoint: nil
      )
    end

    it "is a one-line notification when there's no side and nobody is left" do
      allow(PushSubscription).to receive(:broadcast)

      post :create, params: { pet_id: basil.slug, dosing: { side: "" } }

      expect(PushSubscription).to have_received(:broadcast).with(title: "Basil was dosed", body: nil, except_endpoint: nil)
    end
  end
end
