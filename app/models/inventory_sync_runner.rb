# One inventory import run: holds the raw inventories.csv that was fetched, so the
# InventoryUpdaterJob can read it from the database instead of the SSH server.
class InventorySyncRunner < ApplicationRecord
  enum :status, { pending: "pending", running: "running", completed: "completed", failed: "failed" },
    default: :pending, validate: true

  validates :csv, presence: true

  scope :recent, -> { order(created_at: :desc) }

  def record_success(stats)
    update!(
      status: :completed,
      rows_count: stats[:rows],
      updated_count: stats[:updated],
      linked_count: stats[:linked],
      skipped_count: stats[:skipped],
      failures: stats[:failures],
      error: nil,
      finished_at: Time.current
    )
  end

  def record_failure(message)
    update!(status: :failed, error: message, finished_at: Time.current)
  end
end
