class RemoveLegacyLocationFromInventoryLocations < ActiveRecord::Migration[8.0]
  def change
    remove_column :inventory_locations, :location, :string
  end
end
