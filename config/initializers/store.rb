# Destination WhatsApp number for checkout, international format without "+" (example: 6281234567890).
Rails.application.config.x.whatsapp_number = ENV.fetch("WHATSAPP_NUMBER", "6281234567890")