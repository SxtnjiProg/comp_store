# app/controllers/orders_controller.rb
class OrdersController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [ :liqpay_callback ]
  skip_before_action :authenticate_user!, only: [ :liqpay_callback ]

  # GET /orders/new
  def new
    if @cart.line_items.empty?
      redirect_to cart_path, alert: "Кошик порожній."
      return
    end

    details = session[:pending_order_details] || {}
    @order = current_user.orders.new(
      name: details[:name] || current_user.name.presence || "",
      phone: details[:phone] || "",
      address: details[:address] || ""
    )

    prepare_liqpay_data_with_sdk

    puts "\n--- DEBUG: Value of @liqpay_button_html before rendering view ---\n#{@liqpay_button_html.inspect}\n---------------------------------------------------------------\n"
  end

  # GET /orders/:id
  def show
    if current_user
    @order = current_user.orders.find_by(id: params[:id])
    else
    @order = Order.find_by(id: params[:id])
    end

  if @order.nil?
    redirect_to root_path, alert: "Замовлення не знайдено."
    return
  end

  # 🩵 ось це треба додати:
  @statuses = Order.statuses.keys.map { |s| [ s.humanize, s ] }
  end

  # GET /orders/success
  def success
    # Рендерити success.html.erb
  end
def update
  @order = Order.find(params[:id])

  if current_user.admin?
    if @order.update(order_params)
      redirect_to @order, notice: "Статус замовлення оновлено."
    else
      @statuses = Order.statuses.keys.map { |s| [ s.humanize, s ] }
      flash.now[:alert] = "Не вдалося оновити замовлення."
      render :show, status: :unprocessable_entity
    end
  else
    redirect_to @order, alert: "У вас немає прав на зміну статусу."
  end
end
def order_params
    params.require(:order).permit(:status)
end


  # POST /liqpay_callback
  def liqpay_callback
    puts "\n--- LIQPAY CALLBACK START ---"
    puts "Params: #{params.except(:controller, :action)}"
    STDOUT.flush

    begin
      liqpay = Liqpay::Liqpay.new(
        public_key: Rails.application.credentials.dig(:liqpay, :public_key),
        private_key: Rails.application.credentials.dig(:liqpay, :private_key)
      )

      callback_data = liqpay.decode_data(params[:data])
      Rails.logger.info "LiqPay Callback Payload: #{callback_data.inspect}"

      if [ "success", "sandbox" ].include?(callback_data["status"])
        cart_id_match = callback_data["order_id"]&.match(/^cart_(\d+)_/)
        cart_id = cart_id_match[1].to_i if cart_id_match
        return render plain: "Invalid order_id", status: :bad_request unless cart_id

        cart = Cart.find_by(id: cart_id)
        return render plain: "Cart not found or empty", status: :ok unless cart && cart.line_items.any?

        user = cart.user
        return render plain: "Cart has no user", status: :unprocessable_entity unless user

        transaction_id = callback_data["transaction_id"]
        if Order.exists?(payment_transaction_id: transaction_id)
          Rails.logger.warn "Duplicate transaction: #{transaction_id}"
          return render plain: "OK (Already processed)", status: :ok
        end

        order_details = session.delete(:pending_order_details) || {}

        order = user.orders.new(
          name: order_details[:name].presence || callback_data["sender_first_name"].presence || "Ім'я не вказано",
          phone: order_details[:phone].presence || callback_data["sender_phone"].presence || "Телефон не вказано",
          address: order_details[:address].presence || "Адреса не вказана",
          total: callback_data["amount"].to_d,
          status: :processing,
          payment_transaction_id: transaction_id,
          payment_method: "liqpay"
        )

        if order.save
          order.add_line_items_from_cart(cart)
          cart.destroy
          session[:cart_id] = Cart.create.id if session[:cart_id].to_i == cart_id
          render plain: "OK", status: :ok
        else
          Rails.logger.error "Order save failed: #{order.errors.full_messages.join(', ')}"
          render plain: "Order save error", status: :unprocessable_entity
        end
      else
        Rails.logger.warn "Payment status not success: #{callback_data['status']}"
        render plain: "Payment status not success", status: :ok
      end

    rescue NameError => e
      Rails.logger.error "LiqPay SDK Error: #{e.message}"
      render plain: "Internal server error", status: :internal_server_error
    rescue => e
      Rails.logger.error "Unexpected error: #{e.message}\n#{e.backtrace.join("\n")}"
      render plain: "Internal server error", status: :internal_server_error
    end
  end

  # POST /save_order_details
  def save_order_details
    session[:pending_order_details] = params.require(:order).permit(:name, :phone, :address).to_h
    head :ok
  end

  private

  def calculate_total(cart)
    return 0 unless cart
    cart.line_items.includes(:product).sum { |item| (item.product&.price || 0) * item.quantity }
  end

  def prepare_liqpay_data_with_sdk
    @total ||= calculate_total(@cart)
    if @total <= 0
      @liqpay_button_html = "<div class='alert alert-warning small p-2'>Сума замовлення нульова.</div>".html_safe
      return
    end

    order_id_for_liqpay = "cart_#{@cart.id}_#{Time.now.to_i}"
    public_key = Rails.application.credentials.dig(:liqpay, :public_key)
    private_key = Rails.application.credentials.dig(:liqpay, :private_key)

    if public_key.blank? || private_key.blank?
      error_message = "LiqPay Configuration Error: Missing keys!"
      Rails.logger.error error_message
      @liqpay_button_html = nil
      flash.now[:alert] = error_message
      return
    end

    liqpay = Liqpay::Liqpay.new(public_key: public_key, private_key: private_key)
    is_sandbox = public_key.to_s.start_with?("sandbox_")

    @liqpay_options = {
      action:      "pay",
      amount:      @total.round(2),
      currency:    "UAH",
      description: "Оплата замовлення з кошика ##{@cart.id} в CompStore",
      order_id:    order_id_for_liqpay,
      version:     "3",
      sandbox:     is_sandbox ? "1" : "0",
      result_url:  order_success_url,
      server_url:  liqpay_callback_url(host: "https://tai-nonimbricated-overdogmatically.ngrok-free.dev"),
      language:    "uk"
    }.compact

    @liqpay_button_html = liqpay.cnb_form(@liqpay_options).html_safe
  rescue => e
    Rails.logger.error "LiqPay SDK Error generating cnb_form: #{e.message}"
    @liqpay_button_html = nil
    flash.now[:alert] = "Помилка генерації платіжної форми LiqPay: #{e.message}"
  end
end
