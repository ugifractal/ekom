class AddLocationIdToInventoryLocations < ActiveRecord::Migration[8.0]
  def change
    add_reference :inventory_locations, :location, index: { unique: true }
  end
end
