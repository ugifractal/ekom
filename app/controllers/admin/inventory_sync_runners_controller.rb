module Admin
  class InventorySyncRunnersController < BaseController
    before_action :set_runner, only: [ :download ]

    def index
      @runners = InventorySyncRunner.recent
    end

    def download
      send_data @runner.csv,
        filename: "inventories-runner-#{@runner.id}.csv",
        type: "text/csv",
        disposition: "attachment"
    end

    private

    def set_runner
      @runner = InventorySyncRunner.find(params[:id])
    end
  end
end
