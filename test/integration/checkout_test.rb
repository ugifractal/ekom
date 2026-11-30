require "test_helper"

class CheckoutTest < ActionDispatch::IntegrationTest
  setup do
    @customer = users(:customer)
    @product = products(:one)
  end

  test "guest must sign in before adding to cart" do
    post add_cart_path, params: { product_id: @product.id }

    assert_redirected_to new_user_session_path
  end

  test "customer can add a product to the cart" do
    sign_in @customer

    assert_difference -> { Cart.count }, 1 do
      post add_cart_path, params: { product_id: @product.id, quantity: 2 }
    end

    assert_redirected_to cart_path
    assert_equal 2, @customer.carts.find_by(product: @product).quantity
  end

  test "checkout creates an order and redirects to whatsapp" do
    sign_in @customer
    post add_cart_path, params: { product_id: @product.id, quantity: 2 }

    assert_difference -> { Order.count } => 1, -> { OrderItem.count } => 1 do
      post checkout_path, params: {
        customer_name: "Budi",
        customer_phone: "08123456789",
        address: "Jl. Merdeka No. 1",
        notes: "Tolong dibungkus rapi"
      }
    end

    order = Order.order(:created_at).last
    assert_equal "whatsapp", order.payment_method
    assert_equal "pending", order.status
    assert_equal @product.price * 2, order.total
    assert_equal 1, order.order_items.count
    assert_equal 2, order.order_items.first.quantity

    assert_redirected_to %r{\Ahttps://wa\.me/}
    assert_equal 0, @customer.carts.count
  end

  test "checkout with an empty cart returns to the cart" do
    sign_in @customer

    post checkout_path, params: { customer_name: "Budi", customer_phone: "0812", address: "Jl. Mawar" }

    assert_redirected_to cart_path
  end
end