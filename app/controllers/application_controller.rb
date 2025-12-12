# app/controllers/application_controller.rb

class ApplicationController < ActionController::Base
  # Викликається для автентифікації (Devise)
  # Цей before_action перевіряє, чи користувач увійшов, перед виконанням більшості дій.
  before_action :authenticate_user!

  # Викликається перед всіма іншими діями для встановлення @cart та @build
  before_action :set_cart
  before_action :set_current_build

  # Дозволяє 'name' для реєстрації та редагування профілю Devise
  before_action :configure_permitted_parameters, if: :devise_controller?

  private

  # Встановлення/відновлення кошика (@cart)
  def set_cart
    # 1. Шукаємо кошик за сесією
    if session[:cart_id]
      @cart = Cart.find_by(id: session[:cart_id])

      # Якщо кошик не знайдено, створюємо новий
      unless @cart
        @cart = Cart.create(user: current_user) if current_user.present?
        @cart ||= Cart.create # Створюємо анонімний кошик
        session[:cart_id] = @cart.id
      end
    else
      # 2. Якщо сесія порожня, створюємо новий кошик
      @cart = Cart.create(user: current_user) if current_user.present?
      @cart ||= Cart.create
      session[:cart_id] = @cart.id
    end

    # 3. Прив’язуємо кошик до користувача, якщо він залогінений і кошик ще не має власника
    if current_user && @cart.user.nil?
      @cart.user = current_user
      @cart.save
    end
  end

  # Встановлення/відновлення збірки (@build)
  def set_current_build
    # 1. Шукаємо Build за ID в сесії
    if session[:build_id]
      @build = Build.find_by(id: session[:build_id])
    end

    # 2. Якщо Build не знайдено, створюємо новий
    unless @build
      # Прив'язуємо до користувача, якщо він увійшов
      @build = Build.create(user: current_user) if user_signed_in?
      @build ||= Build.create # Створюємо анонімну збірку
      session[:build_id] = @build.id
    end
  end

  # ============================================
  # DEVise: STRONG PARAMETERS
  # ============================================
  protected

  def configure_permitted_parameters
    # Дозволяє name при реєстрації (sign up)
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :name ])
    # Дозволяє name при редагуванні профілю (account update)
    devise_parameter_sanitizer.permit(:account_update, keys: [ :name ])
  end
end
