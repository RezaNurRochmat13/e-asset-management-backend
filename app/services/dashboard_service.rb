# frozen_string_literal: true

class DashboardService
  def asset_summary
    stats = Asset.select(
      "COUNT(*) AS total_assets",
      "COALESCE(SUM(acquisition_cost), 0) AS total_value",
      "AVG(acquisition_cost) AS average_value"
    ).take

    {
      total_assets: stats.total_assets,
      total_value: stats.total_value,
      average_value: stats.average_value,
      by_status: Asset.group(:status).count
    }
  end

  def location_summary
    location_names = Location.pluck(:id, :name).to_h
    Asset.group(:location_id).count
         .transform_keys { |id| location_names[id] }
  end

  def total_locations
    Location.count
  end

  def recent_activities
    AssetLog.joins("LEFT JOIN users ON users.id = asset_logs.user_id")
            .joins("LEFT JOIN assets ON assets.id = asset_logs.asset_id")
            .order(created_at: :desc)
            .limit(10)
            .pluck(Arel.sql("asset_logs.id"),
                   Arel.sql("users.username"),
                   Arel.sql("assets.name"),
                   :action, :remarks, :created_at)
            .map do |id, user, asset, action, remarks, created_at|
              {
                id: id,
                user: user,
                asset: asset,
                action: action,
                remarks: remarks,
                created_at: created_at
              }
            end
  end
end
