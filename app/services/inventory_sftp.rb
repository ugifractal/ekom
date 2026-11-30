require "net/sftp"

# Shared SFTP settings for the inventories.csv file, read from ENV so the
# fetcher (download) and the exporter (upload) always talk to the same place.
#
# ENV configuration:
#   INVENTORY_SSH_HOST       SSH server host (required)
#   INVENTORY_SSH_USER       defaults to "ugi"
#   INVENTORY_SSH_PORT       defaults to 22
#   INVENTORY_REMOTE_PATH    defaults to "/home/ugi/ekom/inventories.csv"
#   INVENTORY_SSH_PASSWORD   SSH password (optional)
#   INVENTORY_SSH_KEY_PATH   private key path (optional, takes precedence)
#   INVENTORY_SSH_PASSPHRASE private key passphrase (optional)
module InventorySftp
  DEFAULT_REMOTE_PATH = "/home/ugi/ekom/inventories.csv"

  module_function

  def host
    ENV["INVENTORY_SSH_HOST"].presence ||
      raise(ArgumentError, "INVENTORY_SSH_HOST is not set (SSH host of the server hosting inventories.csv)")
  end

  def user
    ENV.fetch("INVENTORY_SSH_USER", "ugi")
  end

  def port
    ENV.fetch("INVENTORY_SSH_PORT", 22).to_i
  end

  def remote_path
    ENV.fetch("INVENTORY_REMOTE_PATH", DEFAULT_REMOTE_PATH)
  end

  def options
    options = { port: port }

    if ENV["INVENTORY_SSH_KEY_PATH"].present?
      options[:keys] = [ File.expand_path(ENV["INVENTORY_SSH_KEY_PATH"]) ]
      options[:keys_only] = true
      options[:passphrase] = ENV["INVENTORY_SSH_PASSPHRASE"] if ENV["INVENTORY_SSH_PASSPHRASE"].present?
    elsif ENV["INVENTORY_SSH_PASSWORD"].present?
      options[:password] = ENV["INVENTORY_SSH_PASSWORD"]
    end

    options
  end

  # Human readable origin of the file, stored on the sync runner.
  def label(remote_path = self.remote_path)
    "sftp://#{host}:#{port}#{remote_path}"
  end
end
