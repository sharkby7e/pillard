require 'rails_helper'

RSpec.describe "Unlocking a device", type: :request do
  let!(:basil) { create(:pet, name: "Basil") }

  def dose
    post "/pets/#{basil.slug}/dosings", params: { dosing: { side: "left" } }
  end

  it "refuses a dose from a locked device" do
    expect { dose }.not_to change(Dosing, :count)
    expect(response).to redirect_to(pet_dosings_path(basil))
  end

  it "asks a locked device for the password when it taps dose" do
    get "/pets/#{basil.slug}/dosings"

    expect(response.body).to have_button("Dose Basil")
    expect(response.body).to have_css("dialog input[type=password]", visible: :all)
    expect(response.body).to have_link("Show me a demo", visible: :all)
    expect(response.body).to have_css("dialog form[action='/pets/basil/dosings']", visible: :all)
  end

  it "logs the dose and unlocks when the password comes with it" do
    post "/pets/#{basil.slug}/dosings", params: { password: "basil", dosing: { side: "left" } }

    expect(basil.dosings.last).to be_left
    expect(response).to redirect_to(root_path)
    get "/pets/#{basil.slug}/dosings"
    expect(response.body).not_to have_css("dialog", visible: :all)
  end

  it "logs nothing when that password is wrong" do
    expect {
      post "/pets/#{basil.slug}/dosings", params: { password: "nope", dialog: "unlock_pet_1", dosing: { side: "left" } }, as: :turbo_stream
    }.not_to change(Dosing, :count)

    expect(response.body).to include("Wrong password")
  end

  it "demos a dose without saving or notifying anything" do
    create(:dosing, pet: basil, side: :left, created_at: 1.day.ago)
    allow(PushSubscription).to receive(:broadcast)

    expect { get "/pets/#{basil.slug}/dosings", params: { demo: true } }.not_to change(Dosing, :count)
    expect(response.body).to have_content(/You dosed\s+Basil\s+just now\s+on the right/)
    expect(response.body).to have_content("Demo only, nothing was saved")
    expect(response.body).to have_css("li:last-child", text: / Dosed/, visible: :all)
    expect(PushSubscription).not_to have_received(:broadcast)
  end

  it "stays unlocked after the right password" do
    post "/unlock", params: { password: "basil" }

    expect(response).to redirect_to(root_path)
    expect { dose }.to change(Dosing, :count).by(1)
  end

  it "stays locked after a wrong password" do
    post "/unlock", params: { password: "nope", dialog: "notifications_unlock" }, as: :turbo_stream

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("Wrong password")
    expect { dose }.not_to change(Dosing, :count)
  end

  it "locks again when the password changes" do
    post "/unlock", params: { password: "basil" }
    allow(Rails.configuration.x).to receive(:dosing_password).and_return("new one")

    expect { dose }.not_to change(Dosing, :count)
  end

  it "renews the cookie on later visits" do
    post "/unlock", params: { password: "basil" }
    get "/"

    expect(response.headers["set-cookie"].to_s).to match(/unlocked=.*expires=/i)
  end

  it "can't be unlocked when no password is configured" do
    allow(Rails.configuration.x).to receive(:dosing_password).and_return(nil)

    post "/unlock", params: { password: "" }

    expect(response).to have_http_status(:unprocessable_content)
  end
end
