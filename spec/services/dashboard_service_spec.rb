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

    # Edge Case: Decimal/Floating Point Acquisition Costs
    it 'returns correct sum and average when assets have decimal cost values' do
      Asset.destroy_all
      create(:asset, location: location, status: 'active', acquisition_cost: 10_000.50)
      create(:asset, location: location, status: 'active', acquisition_cost: 5_000.25)

      summary = service.asset_summary
      expect(summary[:total_assets]).to eq(2)
      expect(summary[:total_value].to_f).to eq(15_000.75)
      expect(summary[:average_value].to_f).to eq(7_500.375)
    end

    # Edge Case: Negative values for acquisition_cost
    it 'returns correct sum and average when assets have negative acquisition costs' do
      Asset.destroy_all
      create(:asset, location: location, status: 'active', acquisition_cost: -5_000)
      create(:asset, location: location, status: 'active', acquisition_cost: 15_000)

      summary = service.asset_summary
      expect(summary[:total_assets]).to eq(2)
      expect(summary[:total_value].to_f).to eq(10_000)
      expect(summary[:average_value].to_f).to eq(5_000)
    end

    # Edge Case: Weird/Empty statuses
    it 'handles statuses with special characters, uppercase, and empty strings' do
      Asset.destroy_all
      create(:asset, location: location, status: 'In-Progress')
      create(:asset, location: location, status: '')
      create(:asset, location: location, status: 'active/main!')

      by_status = service.asset_summary[:by_status]
      expect(by_status).to eq({ 'In-Progress' => 1, '' => 1, 'active/main!' => 1 })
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

    # Edge Case: Locations with 0 assets are excluded from summary
    it 'excludes locations with zero assets' do
      create(:location, name: 'Gudang Empty') # Has no assets

      summary = service.location_summary
      expect(summary.keys).not_to include('Gudang Empty')
    end

    # Edge Case: Location names with special characters
    it 'handles locations with special characters in their name' do
      special_location = create(:location, name: 'Jakarta #1 (Main Depot)!')
      create(:asset, location: special_location)

      summary = service.location_summary
      expect(summary['Jakarta #1 (Main Depot)!']).to eq(1)
    end
  end

  describe '#total_locations' do
    it 'returns the total count of locations' do
      create_list(:location, 3)
      expect(service.total_locations).to eq(Location.count)
    end

    it 'returns 0 when no locations exist' do
      Location.destroy_all
      expect(service.total_locations).to eq(0)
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
      # Make sure no asset logs exist
      AssetLog.destroy_all
      expect(service.recent_activities).to eq([])
    end

    # Edge Case: Multiple activities with the exact same timestamp
    it 'handles stable order check when multiple activities have identical timestamps' do
      AssetLog.destroy_all
      timestamp = Time.current
      logs = create_list(:asset_log, 5, asset: asset, user: user, location: location, created_at: timestamp)

      activities = service.recent_activities
      expect(activities.size).to eq(5)
      # Check that it returns them all successfully without crashing
      expect(activities.map { |a| a[:id] }).to match_array(logs.map(&:id))
    end

    # Edge Case: Nil, blank, and extremely long remarks
    it 'handles nil, blank, and extremely long remarks' do
      AssetLog.destroy_all
      log_nil = create(:asset_log, asset: asset, user: user, location: location, remarks: nil)
      log_blank = create(:asset_log, asset: asset, user: user, location: location, remarks: '')
      long_remarks = 'a' * 1000
      log_long = create(:asset_log, asset: asset, user: user, location: location, remarks: long_remarks)

      activities = service.recent_activities
      expect(activities.find { |a| a[:id] == log_nil.id }[:remarks]).to be_nil
      expect(activities.find { |a| a[:id] == log_blank.id }[:remarks]).to eq('')
      expect(activities.find { |a| a[:id] == log_long.id }[:remarks]).to eq(long_remarks)
    end

    # Edge Case: Handling missing user or asset (LEFT JOIN scenario)
    it 'returns nil for user or asset name if they do not exist' do
      relation_double = double('relation')
      allow(AssetLog).to receive(:joins).and_return(relation_double)
      allow(relation_double).to receive(:joins).and_return(relation_double)
      allow(relation_double).to receive(:order).and_return(relation_double)
      allow(relation_double).to receive(:limit).and_return(relation_double)

      timestamp = Time.current
      allow(relation_double).to receive(:pluck).and_return([
        [1, nil, 'Asset Name', 'updated', 'Remarks', timestamp],
        [2, 'Username', nil, 'updated', 'Remarks', timestamp]
      ])

      activities = service.recent_activities
      expect(activities).to eq([
        { id: 1, user: nil, asset: 'Asset Name', action: 'updated', remarks: 'Remarks', created_at: timestamp },
        { id: 2, user: 'Username', asset: nil, action: 'updated', remarks: 'Remarks', created_at: timestamp }
      ])
    end
  end
end
