class CreateInventoryLocations < ActiveRecord::Migration[8.0]
  def change
    create_table :inventory_locations do |t|
      t.references :product, null: false, foreign_key: true
      t.string :location

      t.timestamps
    end
  end
end
