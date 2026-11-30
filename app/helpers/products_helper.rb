module ProductsHelper
  # Product image URL. Use derivative if available, fallback to original
  # so old images without thumbnails still display.
  def product_image_url(product, version = nil)
    return nil if product.image.blank?

    if version && (derivative = product.image_derivatives[version.to_sym])
      derivative.url
    else
      product.image_url
    end
  end
end