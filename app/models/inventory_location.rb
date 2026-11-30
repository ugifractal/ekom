class InventoryLocation < ApplicationRecord
  belongs_to :product
  belongs_to :location, optional: true

  validates :stock, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
