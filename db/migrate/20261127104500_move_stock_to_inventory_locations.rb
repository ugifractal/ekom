class MoveStockToInventoryLocations < ActiveRecord::Migration[8.0]
  def up
    add_column :inventory_locations, :stock, :integer, default: 0, null: false

    # Stok lama produk dipindahkan ke relasi lokasi pertamanya.
    execute <<~SQL
      UPDATE inventory_locations il
      SET stock = p.inventory
      FROM products p
      WHERE il.product_id = p.id
        AND p.inventory <> 0
        AND il.id = (
          SELECT MIN(il2.id) FROM inventory_locations il2 WHERE il2.product_id = p.id
        )
    SQL

    remove_column :products, :inventory
  end

  def down
    add_column :products, :inventory, :integer, default: 0

    execute <<~SQL
      UPDATE products p
      SET inventory = COALESCE((SELECT SUM(il.stock) FROM inventory_locations il WHERE il.product_id = p.id), 0)
    SQL

    remove_column :inventory_locations, :stock
  end
end
