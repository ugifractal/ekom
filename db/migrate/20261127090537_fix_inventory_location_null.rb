class FixInventoryLocationNull < ActiveRecord::Migration[8.0]
  def change
    change_column_null :inventory_locations, :location_id, true
  end
end
