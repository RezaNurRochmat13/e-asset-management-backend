# frozen_string_literal: true

require 'rails_helper'

RSpec.describe "Api::Dashboard", type: :request do
  let!(:user) { create(:user) }
  let!(:location) { create(:location) }

  let(:token) { JwtUtil.encode(user_id: user.id) }
  let(:headers) { { "Authorization" => "Bearer #{token}" } }

  describe "Authentication & Authorization Edge Cases" do
    it "returns unauthorized when no auth header is provided" do
      get "/api/dashboard/asset_summary"
      expect(response).to have_http_status(:unauthorized)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("error")
      expect(json["message"]).to eq("Unauthorized")
    end

    it "returns unauthorized when the token is malformed" do
      get "/api/dashboard/asset_summary", headers: { "Authorization" => "Bearer invalid-token-string" }
      expect(response).to have_http_status(:unauthorized)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("error")
      expect(json["message"]).to eq("Unauthorized")
    end

    it "returns unauthorized when the token is expired" do
      expired_token = JwtUtil.encode({ user_id: user.id }, 1.hour.ago)
      get "/api/dashboard/asset_summary", headers: { "Authorization" => "Bearer #{expired_token}" }
      expect(response).to have_http_status(:unauthorized)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("error")
      expect(json["message"]).to eq("Unauthorized")
    end

    it "returns unauthorized when the token is for a non-existent user" do
      non_existent_token = JwtUtil.encode(user_id: -1)
      get "/api/dashboard/asset_summary", headers: { "Authorization" => "Bearer #{non_existent_token}" }
      expect(response).to have_http_status(:unauthorized)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("error")
      expect(json["message"]).to eq("Unauthorized")
    end
  end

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

    it "returns correct average and total values when assets have decimal values" do
      Asset.destroy_all
      create(:asset, location: location, status: 'active', acquisition_cost: 10_000.50)
      create(:asset, location: location, status: 'active', acquisition_cost: 5_000.25)

      get "/api/dashboard/asset_summary", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("success")
      expect(json["data"]["total_assets"]).to eq(2)
      expect(json["data"]["total_value"].to_f).to eq(15_000.75)
      expect(json["data"]["average_value"].to_f).to eq(7_500.375)
    end

    it "returns zero counts and null average when database is empty" do
      Asset.destroy_all

      get "/api/dashboard/asset_summary", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("success")
      expect(json["data"]["total_assets"]).to eq(0)
      expect(json["data"]["total_value"].to_f).to eq(0.0)
      expect(json["data"]["average_value"]).to be_nil
      expect(json["data"]["by_status"]).to eq({})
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

    it "excludes locations that have zero assets associated with them" do
      location_a = create(:location, name: "Gudang A")
      create(:location, name: "Empty Gudang") # No assets
      create_list(:asset, 3, location: location_a)

      get "/api/dashboard/location_summary", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("success")
      expect(json["data"].keys).to include("Gudang A")
      expect(json["data"].keys).not_to include("Empty Gudang")
    end

    it "returns empty object when no assets exist" do
      Asset.destroy_all

      get "/api/dashboard/location_summary", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("success")
      expect(json["data"]).to eq({})
    end
  end

  describe "GET /api/dashboard/total_locations" do
    it "returns total number of locations with success status" do
      create_list(:location, 3)

      get "/api/dashboard/total_locations", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("success")
      expect(json["data"]["total"]).to eq(Location.count)
    end

    it "returns 0 when no locations exist" do
      Location.destroy_all

      get "/api/dashboard/total_locations", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("success")
      expect(json["data"]["total"]).to eq(0)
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
      expect(json["data"].first).to include("id", "user", "asset", "action", "remarks", "created_at")
    end

    it "limits the returned list to at most 10 items even when more exist" do
      asset = create(:asset, location: location)
      create_list(:asset_log, 15, asset: asset, user: user, location: location)

      get "/api/dashboard/recent_activities", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("success")
      expect(json["data"]).to be_an(Array)
      expect(json["data"].size).to eq(10)
    end

    it "returns empty array when no activities exist" do
      AssetLog.destroy_all

      get "/api/dashboard/recent_activities", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("success")
      expect(json["data"]).to eq([])
    end
  end
end
