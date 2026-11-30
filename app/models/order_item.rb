class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product, optional: true

  def subtotal
    price.to_f * quantity.to_i
  end
end