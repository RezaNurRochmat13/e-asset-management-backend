# frozen_string_literal: true

require 'rails_helper'

RSpec.describe "Api::Dashboard", type: :request do
  let!(:user) { create(:user) }
  let!(:location) { create(:location) }

  let(:token) { JwtUtil.encode(user_id: user.id) }
  let(:headers) { { "Authorization" => "Bearer #{token}" } }

  describe "GET /api/dashboard/asset_summary" do
    it "returns asset summary with success status" do
      create_list(:asset, 3, location: location, status: 'active')
      create_list(:asset, 2, location: location, status: 'maintenance')

      get "/api/dashboard/asset_summary", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("success")
      expect(json["data"]["total_assets"]).to eq(5)
      expect(json["data"]["by_status"]).to include("active", "maintenance")
    end

    it "returns unauthorized when no auth header" do
      get "/api/dashboard/asset_summary"

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /api/dashboard/location_summary" do
    it "returns location summary with success status" do
      location_a = create(:location, name: "Gudang A")
      location_b = create(:location, name: "Gudang B")
      create_list(:asset, 3, location: location_a)
      create_list(:asset, 2, location: location_b)

      get "/api/dashboard/location_summary", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("success")
      expect(json["data"]).to eq({ "Gudang A" => 3, "Gudang B" => 2 })
    end

    it "returns empty object when no assets exist" do
      get "/api/dashboard/location_summary", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("success")
      expect(json["data"]).to eq({})
    end

    it "returns unauthorized when no auth header" do
      get "/api/dashboard/location_summary"

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /api/dashboard/recent_activities" do
    it "returns recent activities with success status" do
      asset = create(:asset, location: location)
      create_list(:asset_log, 5, asset: asset, user: user, location: location)

      get "/api/dashboard/recent_activities", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("success")
      expect(json["data"]).to be_an(Array)
      expect(json["data"].size).to eq(5)
      expect(json["data"].first).to include("id", "user", "asset", "action", "created_at")
    end

    it "returns empty array when no activities exist" do
      get "/api/dashboard/recent_activities", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("success")
      expect(json["data"]).to eq([])
    end

    it "returns unauthorized when no auth header" do
      get "/api/dashboard/recent_activities"

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
