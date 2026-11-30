class DedupeLocations < ActiveRecord::Migration[8.0]
  def up
    duplicate_names = select_values("SELECT name FROM locations GROUP BY name HAVING COUNT(*) > 1")

    duplicate_names.each do |name|
      ids = select_values("SELECT id FROM locations WHERE #{connection.quote_column_name('name')} = #{connection.quote(name)} ORDER BY id")
      keep_id = ids.shift
      next if ids.empty?

      quoted_ids = ids.map { |id| connection.quote(id) }.join(", ")
      execute("UPDATE inventory_locations SET location_id = #{connection.quote(keep_id)} WHERE location_id IN (#{quoted_ids})")
      execute("DELETE FROM locations WHERE id IN (#{quoted_ids})")
    end

    add_index :locations, :name, unique: true
  end

  def down
    remove_index :locations, :name
  end
end
