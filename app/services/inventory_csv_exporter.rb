require "csv"

# Builds inventories.csv (sku,handle,stock) from the stock currently stored in
# the database and can push it to the SSH server the app fetches it from.
#
# Usage:
#   InventoryCsvExporter.new.csv                       # => "sku,handle,stock\n..."
#   InventoryCsvExporter.new.write("inventories.csv")  # writes the file
#   InventoryCsvExporter.new.upload                    # uploads to InventorySftp.remote_path
class InventoryCsvExporter
  HEADERS = %w[sku handle stock].freeze

  def csv
    CSV.generate do |out|
      out << HEADERS
      rows.each { |row| out << row }
    end
  end

  # Writes the CSV to disk and returns the path.
  def write(path)
    File.binwrite(path, csv)
    path
  end

  # Uploads the CSV to the inventory server, overriding the remote path when given.
  def upload(csv_text = csv, remote_path: InventorySftp.remote_path)
    Net::SFTP.start(InventorySftp.host, InventorySftp.user, InventorySftp.options) do |sftp|
      sftp.upload!(StringIO.new(csv_text), remote_path)
    end

    InventorySftp.label(remote_path)
  end

  # One row per SKU and location that currently exists, sorted for stable diffs.
  def rows
    InventoryLocation
      .joins(:product, :location)
      .order("products.sku ASC", "locations.handle ASC")
      .pluck("products.sku", "locations.handle", "inventory_locations.stock")
  end
end
