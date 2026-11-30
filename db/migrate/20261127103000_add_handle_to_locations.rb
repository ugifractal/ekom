class AddHandleToLocations < ActiveRecord::Migration[8.0]
  def up
    add_column :locations, :handle, :string

    select_all("SELECT id, name FROM locations ORDER BY id").each do |row|
      base = row["name"].to_s.parameterize.presence || "lokasi"
      handle = base
      suffix = 1
      while select_value("SELECT 1 FROM locations WHERE handle = #{quote(handle)}")
        suffix += 1
        handle = "#{base}-#{suffix}"
      end

      execute "UPDATE locations SET handle = #{quote(handle)} WHERE id = #{quote(row['id'])}"
    end

    change_column_null :locations, :handle, false
    add_index :locations, :handle, unique: true
  end

  def down
    remove_index :locations, :handle
    remove_column :locations, :handle
  end
end
