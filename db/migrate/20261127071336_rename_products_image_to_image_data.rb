class RenameProductsImageToImageData < ActiveRecord::Migration[8.0]
  def change
    rename_column :products, :image, :image_data
  end
end