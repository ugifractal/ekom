class CreateInventorySyncRunners < ActiveRecord::Migration[8.0]
  def change
    create_table :inventory_sync_runners do |t|
      t.text :csv, null: false
      t.string :source_path
      t.string :status, null: false, default: "pending"
      t.integer :rows_count, null: false, default: 0
      t.integer :updated_count, null: false, default: 0
      t.integer :linked_count, null: false, default: 0
      t.integer :skipped_count, null: false, default: 0
      t.jsonb :failures, null: false, default: []
      t.text :error
      t.datetime :started_at
      t.datetime :finished_at
      t.timestamps
    end

    add_index :inventory_sync_runners, :status
    add_index :inventory_sync_runners, :created_at
  end
end
