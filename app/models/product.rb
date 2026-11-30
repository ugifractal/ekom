class Product < ApplicationRecord
  validates :sku, uniqueness: true, length: { maximum: 64 }, allow_nil: true
  validates :name, presence: true, length: { maximum: 255 }
  validates :description, length: { maximum: 1000 }
  validates :price, numericality: { greater_than: 0, only_integer: false }

  has_many :inventory_locations, class_name: 'InventoryLocation', dependent: :destroy
  has_many :locations, through: :inventory_locations

  # Stok untuk lokasi yang tidak punya baris inventory ditampilkan 0 dan tidak
  # pernah disimpan, supaya import/CSV tetap satu-satunya yang menentukan stok.
  accepts_nested_attributes_for :inventory_locations, allow_destroy: true,
    reject_if: ->(attributes) do
      attributes["id"].blank? &&
        (attributes["location_id"].blank? || attributes["stock"].to_s.strip.to_i.zero?)
    end

  include ImageUploader::Attachment(:image)

  attr_accessor :remove_image

  before_validation { self.sku = sku.presence }

  before_save :destroy_image_if_requested

  # Total stok dari seluruh lokasi inventory.
  def inventory
    inventory_locations.sum(&:stock)
  end

  # Stok per lokasi untuk semua lokasi; lokasi tanpa baris inventory tampil 0.
  # Nilainya untuk ditampilkan saja, tidak membuat record baru.
  def stock_per_location
    stocks = inventory_locations.index_by(&:location_id)
    Location.order(:name).map do |location|
      { location: location, stock: stocks[location.id]&.stock || 0 }
    end
  end

  # Satu baris per lokasi untuk form admin. Lokasi yang belum punya baris
  # inventory dibangun dengan stok 0, dan hanya tersimpan bila stoknya diisi
  # lebih dari 0 (lihat reject_if di atas).
  def inventory_location_rows
    @inventory_location_rows ||= begin
      existing = inventory_locations.index_by(&:location_id)
      Location.order(:name).map do |location|
        existing[location.id] || inventory_locations.build(location: location, stock: 0)
      end
    end
  end

  private

  def destroy_image_if_requested
    return unless remove_image.to_s == "1"
    return if image_attacher.cached? # unggahan baru menggantikan gambar lama

    image_attacher.destroy
    self.image_data = nil
  end
end