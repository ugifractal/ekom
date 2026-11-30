class CartsController < ApplicationController
  before_action :authenticate_user!

  def show
    @cart_items = current_user.carts.includes(:product).order(:created_at)
    @total = cart_total(@cart_items)
  end

  def add
    product = Product.find(params[:product_id])
    quantity = params.fetch(:quantity, 1).to_i
    quantity = 1 if quantity < 1

    item = current_user.carts.find_or_initialize_by(product: product)
    item.quantity = item.quantity.to_i + quantity
    item.save!

    redirect_to cart_path, notice: "#{product.name} ditambahkan ke keranjang."
  end

  def update_item
    item = current_user.carts.find(params[:id])
    quantity = params[:quantity].to_i

    if quantity.positive?
      item.update!(quantity: quantity)
    else
      item.destroy!
    end

    redirect_to cart_path, notice: "Keranjang diperbarui."
  end

  def remove_item
    current_user.carts.find(params[:id]).destroy!

    redirect_to cart_path, notice: "Item dihapus dari keranjang."
  end

  private

  def cart_total(items)
    items.sum { |item| item.product.price * item.quantity }
  end
end