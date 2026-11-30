module Admin
  class OrdersController < BaseController
    before_action :set_order, only: [:show, :edit, :update, :destroy]

    def index
      @orders = Order.includes(:user).order(created_at: :desc)
    end

    def show
    end

    def edit
    end

    def update
      if @order.update(order_params)
        redirect_to admin_order_path(@order), notice: "Status pesanan diperbarui."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @order.destroy
      redirect_to admin_orders_path, notice: "Pesanan dihapus.", status: :see_other
    end

    private

    def set_order
      @order = Order.find(params[:id])
    end

    def order_params
      params.require(:order).permit(:status)
    end
  end
end