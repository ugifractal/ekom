class RemoveInventoryLocationFromProducts < ActiveRecord::Migration[8.0]
  def change
    remove_column :products, :inventory_location
  end
end
