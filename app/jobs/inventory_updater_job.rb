require "csv"

# Syncs per-location stock from the inventories.csv stored on an
# InventorySyncRunner. The CSV itself is imported by the inventory:sync rake
# task (see lib/tasks/inventory.rake), which saves the file in the database and
# enqueues this job with the runner id.
#
# CSV format: sku,handle,stock
#
# Usage:
#   InventoryUpdaterJob.perform_later(inventory_sync_runner.id)
class InventoryUpdaterJob < ApplicationJob
  queue_as :default

  def perform(runner_id)
    runner = InventorySyncRunner.find(runner_id)
    runner.update!(status: :running, started_at: Time.current, error: nil)

    stats = { rows: 0, updated: 0, linked: 0, skipped: 0, failures: [] }

    # The whole file is applied atomically: either every row is committed or the
    # import leaves the stock untouched. Rows with invalid data are still skipped,
    # but a database error aborts (and rolls back) the entire run.
    Product.transaction do
      each_row(runner.csv) do |row, line|
        stats[:rows] += 1
        process_row(row, line, stats)
      end

      sleep(120) # simulate a long-running job to test Sidekiq's retry mechanism
    end

    runner.record_success(stats)

    Rails.logger.info(
      "[InventoryUpdaterJob] finished runner=#{runner.id} rows=#{stats[:rows]} " \
      "updated=#{stats[:updated]} linked=#{stats[:linked]} skipped=#{stats[:skipped]} " \
      "failures=#{stats[:failures].size}"
    )
    stats[:failures].each { |failure| Rails.logger.warn("[InventoryUpdaterJob] #{failure}") }

    stats
  rescue StandardError => e
    mark_failed(runner, e)
    raise
  end

  private

  def each_row(csv_text)
    csv = CSV.new(csv_text.to_s.sub(/\A\uFEFF/, ""),
      headers: true,
      skip_blanks: true,
      header_converters: ->(header) { header.to_s.strip.downcase })

    csv.each { |row| yield row, csv.lineno }
  end

  def process_row(row, line, stats)
    sku = row["sku"].to_s.strip
    handle = row["handle"].to_s.strip.downcase
    stock = Integer(row["stock"].to_s.strip, exception: false)

    unless sku.present? && handle.present? && stock && !stock.negative?
      return skip(stats, line, "invalid data (sku=#{sku.inspect}, handle=#{handle.inspect}, stock=#{row['stock'].inspect})")
    end

    product = Product.find_by(sku: sku)
    location = Location.find_by(handle: handle)
    return skip(stats, line, "sku #{sku.inspect} not found") if product.nil?
    return skip(stats, line, "handle #{handle.inspect} not found") if location.nil?

    Product.transaction do
      link = product.inventory_locations.find_or_create_by!(location: location)
      stats[:linked] += 1 if link.previously_new_record?
      link.update!(stock: stock)
    end

    stats[:updated] += 1
  end

  def skip(stats, line, reason)
    stats[:skipped] += 1
    stats[:failures] << "row #{line}: #{reason}"
  end

  def mark_failed(runner, error)
    return if runner.nil?

    runner.record_failure("#{error.class}: #{error.message}")
  rescue ActiveRecord::ActiveRecordError => e
    Rails.logger.error("[InventoryUpdaterJob] could not mark runner #{runner.id} as failed: #{e.message}")
  end
end
