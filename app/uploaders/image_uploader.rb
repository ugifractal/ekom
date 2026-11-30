class ImageUploader < Shrine
  plugin :derivatives, create_on_promote: true

  # Thumbnail 400x400 (fit within bounds, no cropping)
  Attacher.derivatives_processor do |original|
    vips = ImageProcessing::Vips.source(original)
    { thumb: vips.resize_to_limit!(400, 400) }
  end

  # Allowed image types and a sane size limit
  Attacher.validate do
    validate_mime_type %w[image/jpeg image/png image/webp image/gif], message: "harus berupa gambar (jpg, png, webp, gif)"
    validate_max_size 5 * 1024 * 1024, message: "maksimal 5 MB"
  end
end