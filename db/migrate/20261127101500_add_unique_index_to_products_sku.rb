class AddUniqueIndexToProductsSku < ActiveRecord::Migration[8.0]
  def up
    # String kosong akan bentrok dengan unique index; SKU kosong disimpan sebagai NULL.
    execute "UPDATE products SET sku = NULL WHERE sku = ''"

    remove_index :products, :sku
    add_index :products, :sku, unique: true
  end

  def down
    remove_index :products, :sku
    add_index :products, :sku
  end
end
