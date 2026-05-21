# frozen_string_literal: true

class DashboardService
  def asset_summary
    {
      total_assets: Asset.count,
      total_value: Asset.sum(:acquisition_cost),
      average_value: Asset.average(:acquisition_cost),
      by_status: Asset.group(:status).count
    }
  end

  def location_summary
    Asset.joins(:location).group("locations.name").count
  end

  def recent_activities
    AssetLog.includes(:user, :asset)
            .order(created_at: :desc)
            .limit(10)
            .map do |log|
              {
                id: log.id,
                user: log.user&.username,
                asset: log.asset&.name,
                action: log.action,
                remarks: log.remarks,
                created_at: log.created_at
              }
            end
  end
end
