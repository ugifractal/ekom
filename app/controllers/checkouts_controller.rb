class CheckoutsController < ApplicationController
  before_action :authenticate_user!
  before_action :load_cart

  def new
    redirect_to cart_path, alert: "Keranjang masih kosong." if @cart_items.empty?
  end

  def create
    return redirect_to(cart_path, alert: "Keranjang masih kosong.") if @cart_items.empty?

    if [params[:customer_name], params[:customer_phone], params[:address]].any?(&:blank?)
      return redirect_to(checkout_path, alert: "Nama, nomor WhatsApp, dan alamat wajib diisi.")
    end

    order = nil

    ActiveRecord::Base.transaction do
      order = current_user.orders.create!(
        status: "pending",
        total: @total,
        payment_method: "whatsapp",
        customer_name: params[:customer_name],
        customer_phone: params[:customer_phone],
        address: params[:address],
        notes: params[:notes]
      )

      @cart_items.each do |item|
        order.order_items.create!(
          product: item.product,
          name: item.product.name,
          price: item.product.price,
          quantity: item.quantity
        )
      end

      current_user.carts.destroy_all
    end

    redirect_to whatsapp_url(order), allow_other_host: true
  end

  private

  def load_cart
    @cart_items = current_user.carts.includes(:product).order(:created_at)
    @total = @cart_items.sum { |item| item.product.price * item.quantity }
  end

  def whatsapp_url(order)
    "https://wa.me/#{whatsapp_number}?text=#{CGI.escape(whatsapp_message(order))}"
  end

  def whatsapp_number
    Rails.application.config.x.whatsapp_number.to_s.delete("^0-9")
  end

  def whatsapp_message(order)
    lines = ["Halo Ekom Store, saya ingin memesan:", ""]

    order.order_items.each_with_index do |item, index|
      lines << "#{index + 1}. #{item.name} x#{item.quantity} - #{format_rupiah(item.subtotal)}"
    end

    lines << ""
    lines << "Total: #{format_rupiah(order.total)}"
    lines << "Nomor pesanan: ##{order.id}"
    lines << ""
    lines << "Nama: #{order.customer_name}"
    lines << "No. WhatsApp: #{order.customer_phone}"
    lines << "Alamat: #{order.address}"
    lines << "Catatan: #{order.notes}" if order.notes.present?

    lines.join("\n")
  end

  def format_rupiah(amount)
    ActiveSupport::NumberHelper.number_to_currency(amount, unit: "Rp ", precision: 0, delimiter: ".", separator: ",")
  end
end