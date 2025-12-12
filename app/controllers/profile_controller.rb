# app/controllers/profile_controller.rb

class ProfileController < ApplicationController
  before_action :authenticate_user!
  # === ОНОВЛЕНО: Додаємо :admin_panel до authorize_admin! ===
  before_action :authorize_admin!, only: [ :admin_panel ]

  def index
    @user = current_user
    @current_section = "profile"
  end

  # === ОНОВЛЕНО: Завантажуємо замовлення користувача ===
  def orders
    @user = current_user
    @current_section = "orders"
    # Завантажуємо замовлення поточного користувача, найновіші спочатку
    @orders = @user.orders.order(created_at: :desc)
  end
  # ====================================================

  def settings
    @user = current_user
    @current_section = "settings"
  end

  # === ОНОВЛЕНО: Завантажуємо ВСІ замовлення для адміна ===
  def admin_panel
    @user = current_user
    @current_section = "admin_panel"

    @products = Product.all.eager_load(:category)
    @categories = Category.all
    # Завантажуємо всі замовлення, включаючи інформацію про користувача, найновіші спочатку
    @all_orders = Order.includes(:user).order(created_at: :desc)
  end
  # ====================================================

  private
    def authorize_admin!
      unless current_user.admin?
        redirect_to user_root_path, alert: "У вас немає прав адміністратора для цієї панелі."
      end
    end
end
