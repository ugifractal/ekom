require "test_helper"

class AdminProductImagesTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:admin)
    @customer = users(:customer)
  end

  test "admin can create a product with an image" do
    sign_in @admin

    assert_difference -> { Product.count }, 1 do
      post admin_products_path, params: {
        product: {
          name: "Kaos Shrine",
          description: "Produk dengan gambar",
          price: 35_000,
          image: fixture_file_upload("product.png", "image/png")
        }
      }
    end

    product = Product.order(:created_at).last
    assert_redirected_to admin_product_path(product)
    assert product.image.present?, "expected Shrine to attach the uploaded image"
    assert_equal "image/png", product.image.mime_type
    assert product.image_derivatives[:thumb].present?, "expected a thumb derivative to be generated"
  end

  test "uploading a non-image file is rejected" do
    sign_in @admin

    assert_no_difference -> { Product.count } do
      post admin_products_path, params: {
        product: {
          name: "Bukan Gambar",
          description: "File salah",
          price: 1_000,
          image: fixture_file_upload("not_an_image.txt", "text/plain")
        }
      }
    end

    assert_response :unprocessable_entity
  end

  test "customer cannot access admin products" do
    sign_in @customer

    get admin_products_path

    assert_redirected_to root_path
  end

  test "storefront renders the uploaded image url" do
    sign_in @admin

    post admin_products_path, params: {
      product: {
        name: "Hoodie Shrine",
        description: "Hoodie",
        price: 50_000,
        image: fixture_file_upload("product.png", "image/png")
      }
    }
    product = Product.order(:created_at).last

    sign_out @admin
    get root_path

    assert_response :success
    assert_match product.image_derivatives[:thumb].url, response.body
  end
end