# frozen_string_literal: true

class AddIndexesForDashboardPerformance < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def change
    add_index :asset_logs, :created_at, algorithm: :concurrently
    add_index :assets, :status, algorithm: :concurrently
  end
end
