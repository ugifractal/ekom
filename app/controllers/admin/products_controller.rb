module Admin
  class ProductsController < BaseController
    before_action :set_product, only: [:show, :edit, :update, :destroy]

    PER_PAGE = 20

    def index
      scope = Product.includes(:inventory_locations).order(created_at: :desc, id: :desc)
      @per_page = PER_PAGE
      @total_products = scope.count
      @total_pages = @total_products.zero? ? 1 : ((@total_products - 1) / PER_PAGE) + 1
      @page = params[:page].to_i
      @page = 1 if @page < 1
      @page = @total_pages if @page > @total_pages
      @products = scope.offset((@page - 1) * PER_PAGE).limit(PER_PAGE)
    end

    def show
    end

    def new
      @product = Product.new
    end

    def create
      @product = Product.new(product_params)
      if @product.save
        redirect_to admin_product_path(@product), notice: "Produk berhasil dibuat."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @product.update(product_params)
        redirect_to admin_product_path(@product), notice: "Produk berhasil diperbarui."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @product.destroy
      redirect_to admin_products_path, notice: "Produk berhasil dihapus.", status: :see_other
    end

    private

    def set_product
      @product = Product.find(params[:id])
    end

    def product_params
      params.require(:product).permit(
        :name, :sku, :description, :price, :image, :remove_image,
        inventory_locations_attributes: [:id, :location_id, :stock, :_destroy]
      )
    end
  end
end