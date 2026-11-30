class ChangeProductsImageToText < ActiveRecord::Migration[8.0]
  def up
    change_column :products, :image, :text
  end

  def down
    change_column :products, :image, :string
  end
end