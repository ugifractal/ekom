module Admin
  class LocationsController < BaseController
    before_action :set_location, only: [:edit, :update, :destroy]

    def index
      @locations = Location.order(:name)
    end

    def new
      @location = Location.new
    end

    def create
      @location = Location.new(location_params)
      if @location.save
        redirect_to admin_locations_path, notice: "Lokasi berhasil dibuat."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @location.update(location_params)
        redirect_to admin_locations_path, notice: "Lokasi berhasil diperbarui."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @location.destroy
      redirect_to admin_locations_path, notice: "Lokasi berhasil dihapus.", status: :see_other
    end

    private

    def set_location
      @location = Location.find(params[:id])
    end

    def location_params
      params.require(:location).permit(:name, :handle)
    end
  end
end
