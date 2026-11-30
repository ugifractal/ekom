require "fileutils"

# Downloads inventories.csv from the SSH server over SFTP (connection settings
# live in InventorySftp) and archives a copy on disk as a backup, so the raw file
# survives even when the import fails.
#
# ENV configuration (besides the InventorySftp ones):
#   INVENTORY_BACKUP_DIR     defaults to storage/inventory_backups
#   INVENTORY_BACKUP_KEEP    number of backups to keep, defaults to 30
class InventoryCsvFetcher
  BACKUP_DIR = Rails.root.join("storage", "inventory_backups")
  BACKUP_RETENTION = 30

  def self.call
    new.call
  end

  def call
    csv = download
    raise "downloaded #{source_label} is empty" if csv.strip.empty?

    archive(csv)
    csv
  end

  # Human readable origin of the fetched file, stored on the sync runner.
  def source_label
    InventorySftp.label
  end

  private

  def download
    # Net::SFTP.start returns its own session instead of the block value, so the
    # downloaded CSV has to be captured explicitly.
    csv = nil
    Net::SFTP.start(InventorySftp.host, InventorySftp.user, InventorySftp.options) do |sftp|
      csv = sftp.download!(InventorySftp.remote_path)
    end
    csv.to_s
  end

  # Stores the downloaded CSV verbatim and returns the path (nil when the
  # backup could not be written; the import still runs).
  def archive(csv_text)
    FileUtils.mkdir_p(backup_dir)
    path = backup_dir.join("inventories-#{Time.current.utc.strftime('%Y%m%dT%H%M%S%L')}.csv")
    File.binwrite(path, csv_text.to_s)
    prune_backups
    Rails.logger.info("[InventoryCsvFetcher] archived CSV to #{path}")
    path.to_s
  rescue SystemCallError => e
    Rails.logger.warn("[InventoryCsvFetcher] could not write CSV backup: #{e.message}")
    nil
  end

  def prune_backups
    backups = Dir.glob(backup_dir.join("inventories-*.csv")).sort
    (backups - backups.last(backup_keep)).each { |old| FileUtils.rm_f(old) }
  end

  def backup_dir
    @backup_dir ||= Pathname.new(File.expand_path(ENV.fetch("INVENTORY_BACKUP_DIR", BACKUP_DIR)))
  end

  def backup_keep
    keep = ENV.fetch("INVENTORY_BACKUP_KEEP", BACKUP_RETENTION).to_i
    keep.positive? ? keep : BACKUP_RETENTION
  end
end
