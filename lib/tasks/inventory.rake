namespace :inventory do
  desc "Fetch inventories.csv (SFTP, or the given local file), save it as an InventorySyncRunner and enqueue InventoryUpdaterJob"
  task :sync, [ :file ] => :environment do |_task, args|
    file = args[:file].presence
    fetcher = InventoryCsvFetcher.new unless file

    csv = file ? File.binread(File.expand_path(file)) : fetcher.call
    source_path = file ? File.expand_path(file) : fetcher.source_label

    runner = InventorySyncRunner.create!(csv: csv, source_path: source_path)
    InventoryUpdaterJob.perform_later(runner.id)

    puts "Created InventorySyncRunner ##{runner.id} (#{runner.csv.bytesize} bytes) from #{source_path}"
    puts "Enqueued InventoryUpdaterJob with id=#{runner.id}"
  end

  desc "Write inventories.csv from the current stock and upload it to the SFTP server"
  task :export, [ :file, :remote_path ] => :environment do |_task, args|
    path = File.expand_path(args[:file].presence || "inventories.csv")
    exporter = InventoryCsvExporter.new

    csv = exporter.csv
    exporter.write(path)
    puts "Wrote #{path} (#{csv.lines.size - 1} rows, #{csv.bytesize} bytes)"

    source = exporter.upload(csv, remote_path: args[:remote_path].presence || InventorySftp.remote_path)
    puts "Uploaded #{csv.bytesize} bytes to #{source}"
  end
end
