class CreateLocations < ActiveRecord::Migration[8.0]
  def change
    create_table :locations do |t|
      t.string :name
      t.timestamps
    end
    Location.create name: 'Gudang Utama'
    Location.create name: 'Gudang Cabang'
    Location.create name: 'Toko A'
    Location.create name: 'Toko B'
    Location.create name: 'Drop Shipping'
  end
end
