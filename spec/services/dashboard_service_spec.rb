# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DashboardService, type: :service do
  let(:service) { DashboardService.new }
  let(:location) { create(:location) }
  let(:user) { create(:user) }

  describe '#asset_summary' do
    let!(:assets) do
      create_list(:asset, 3, location: location, status: 'active', acquisition_cost: 10_000_000) +
        create_list(:asset, 2, location: location, status: 'maintenance', acquisition_cost: 5_000_000)
    end

    it 'returns total count of assets' do
      expect(service.asset_summary[:total_assets]).to eq(5)
    end

    it 'returns total value of all assets' do
      expect(service.asset_summary[:total_value]).to eq(40_000_000)
    end

    it 'returns average value of assets' do
      expect(service.asset_summary[:average_value]).to eq(8_000_000)
    end

    it 'returns count of assets grouped by status' do
      by_status = service.asset_summary[:by_status]
      expect(by_status).to eq({ 'active' => 3, 'maintenance' => 2 })
    end

    it 'returns zero counts when no assets exist' do
      Asset.destroy_all

      summary = service.asset_summary
      expect(summary[:total_assets]).to eq(0)
      expect(summary[:total_value]).to eq(0)
      expect(summary[:average_value]).to be_nil
      expect(summary[:by_status]).to eq({})
    end
  end

  describe '#location_summary' do
    let(:location_a) { create(:location, name: 'Gudang A') }
    let(:location_b) { create(:location, name: 'Gudang B') }

    before do
      create_list(:asset, 3, location: location_a)
      create_list(:asset, 2, location: location_b)
    end

    it 'returns asset count grouped by location name' do
      summary = service.location_summary
      expect(summary).to eq({ 'Gudang A' => 3, 'Gudang B' => 2 })
    end

    it 'returns empty hash when no assets exist' do
      Asset.destroy_all

      expect(service.location_summary).to eq({})
    end
  end

  describe '#recent_activities' do
    let!(:asset) { create(:asset, location: location) }

    it 'returns the 10 most recent activities' do
      create_list(:asset_log, 12, asset: asset, user: user, location: location)

      activities = service.recent_activities
      expect(activities.size).to eq(10)
    end

    it 'orders activities from newest to oldest' do
      create_list(:asset_log, 5, asset: asset, user: user, location: location)

      activities = service.recent_activities
      expect(activities.each_cons(2).all? { |a, b| a[:created_at] >= b[:created_at] }).to be true
    end

    it 'includes user, asset, action, remarks, and created_at' do
      log = create(:asset_log, asset: asset, user: user, location: location,
                   action: 'updated', remarks: 'Changed name')

      activity = service.recent_activities.first
      expect(activity[:id]).to eq(log.id)
      expect(activity[:user]).to eq(user.username)
      expect(activity[:asset]).to eq(asset.name)
      expect(activity[:action]).to eq('updated')
      expect(activity[:remarks]).to eq('Changed name')
      expect(activity[:created_at]).to be_present
    end

    it 'includes remarks in the activity' do
      log = create(:asset_log, asset: asset, user: user, location: location,
                   action: 'updated', remarks: 'Changed price')

      activity = service.recent_activities.first
      expect(activity[:remarks]).to eq('Changed price')
    end

    it 'returns empty array when no activities exist' do
      expect(service.recent_activities).to eq([])
    end
  end
end
