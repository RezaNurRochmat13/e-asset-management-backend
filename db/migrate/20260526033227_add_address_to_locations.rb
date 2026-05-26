class AddAddressToLocations < ActiveRecord::Migration[8.1]
  def change
    add_column :locations, :address, :string
  end
end
