class CreateOrderItems < ActiveRecord::Migration[8.0]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product, null: true, foreign_key: { on_delete: :nullify }
      t.string :name
      t.float :price
      t.integer :quantity

      t.timestamps
    end
  end
end
