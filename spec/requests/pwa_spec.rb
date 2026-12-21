require 'rails_helper'

RSpec.describe "PWA files", type: :request do
  it "serves the manifest" do
    get "/manifest.json"

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body["name"]).to eq "Pillard"
  end

  it "serves the service worker" do
    get "/service-worker.js"

    expect(response).to have_http_status(:ok)
    expect(response.body).to include 'addEventListener("push"'
  end
end
