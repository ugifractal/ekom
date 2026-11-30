class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy

  STATUSES = ["pending", "paid", "shipped", "completed", "cancelled"].freeze

  validates :status, inclusion: { in: STATUSES }
end