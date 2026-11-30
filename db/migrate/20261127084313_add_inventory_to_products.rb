class AddInventoryToProducts < ActiveRecord::Migration[8.0]
  def change
    add_column :products, :inventory, :integer, default: 0
    add_column :products, :inventory_location, :string
  end
end