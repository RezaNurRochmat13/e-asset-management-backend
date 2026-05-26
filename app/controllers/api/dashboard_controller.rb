# frozen_string_literal: true

class Api::DashboardController < ApplicationController
  before_action :authenticate_user!

  def asset_summary
    summary = service.asset_summary

    render json: {
      status: "success",
      data: summary
    }
  end

  def location_summary
    summary = service.location_summary

    render json: {
      status: "success",
      data: summary
    }
  end

  def total_locations
    count = service.total_locations

    render json: {
      status: "success",
      data: { total: count }
    }
  end

  def recent_activities
    activities = service.recent_activities

    render json: {
      status: "success",
      data: activities
    }
  end

  private

  def service
    @service ||= DashboardService.new
  end
end
