# config/routes.rb

Rails.application.routes.draw do
  get "builds/show"
  get "builds/add_component"
  get "builds/remove_component"
  # ============================================
  # 1. ГОЛОВНА СТОРІНКА
  # ============================================
  root "pages#index"

  # ============================================
  # 2. АВТЕНТИФІКАЦІЯ ТА ПРОФІЛЬ (Devise)
  # ============================================

  # Маршрути Devise для користувачів
  devise_for :users

  # Маршрути для особистого кабінету користувача
  scope :profile, as: "profile" do
    get "/", to: "profile#index", as: :root # user_root_path буде вказувати сюди
    get "orders", to: "profile#orders", as: :orders
    get "settings", to: "profile#settings", as: :settings
    get "admin", to: "profile#admin_panel", as: :admin_panel
  end
  # Додатковий хелпер user_root_path для Devise
  get "profile", to: "profile#index", as: :user_root

  # ============================================
  # 3. МАГАЗИН (Товари, Категорії, Кошик, ВІДГУКИ)
  # ============================================

  # Маршрути для продуктів та вкладені маршрути для відгуків (НОВЕ)
  resources :products do
    resources :reviews, only: [ :create, :destroy ]
  end

  resources :categories
  resource :cart, only: [ :show, :destroy ]
  resources :line_items, only: [ :create, :destroy ]
  get "audience/:audience_type", to: "products#index", as: :filter_by_audience

  # ============================================
  # 4. ЗАМОВЛЕННЯ ТА ОПЛАТА (LiqPay)
  # ============================================

  # === Спочатку специфічні маршрути ===
  get "orders/success", to: "orders#success", as: "order_success"
  post "/liqpay_callback", to: "orders#liqpay_callback", as: "liqpay_callback"
  post "orders/save_details", to: "orders#save_order_details", as: "save_order_details"

  # === Потім загальні ресурси ===
  # *** ВИПРАВЛЕНО: Додано :update для зміни статусу замовлення ***
  resources :orders, only: [ :new, :show, :update ] do
    get "payment_button", on: :collection
  end
  # ============================================
  resource :build, only: [ :show, :destroy ], path: "assembly" do
    post "add_component", on: :member
    delete "remove_component", on: :member
    post "to_cart", on: :member, as: :add_to_cart
  end
  # Reveal health status on /up
  get "up" => "rails/health#show", as: :rails_health_check
end
