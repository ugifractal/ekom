class Location < ApplicationRecord
  has_many :inventory_locations, dependent: :nullify
  has_many :products, through: :inventory_locations

  before_validation :generate_handle, if: -> { handle.blank? }

  validates :name, presence: true, uniqueness: { case_sensitive: false }, length: { maximum: 128 }
  validates :handle, presence: true, uniqueness: true, length: { maximum: 128 },
    format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/, message: "hanya boleh huruf kecil, angka, dan tanda hubung (-)" }

  private

  def generate_handle
    self.handle = name.to_s.parameterize
  end
end
