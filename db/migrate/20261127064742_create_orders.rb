class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :status
      t.float :total
      t.text :address
      t.string :payment_method

      t.timestamps
    end
  end
end
