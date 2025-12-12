# app/controllers/products_controller.rb

class ProductsController < ApplicationController
  before_action :authenticate_user!, except: [ :index, :show ]
  before_action :authorize_admin!, only: [ :new, :create, :edit, :update, :destroy ]

  before_action :set_product, only: %i[ show edit update destroy ]

  # ============================================
  # 1. КОНФІГУРАЦІЯ ФІЛЬТРІВ
  # ============================================
  FILTERABLE_KEYS = {
    "Ноутбуки" => [ "Марка", "Процесор", "Відеокарта", "Оперативна пам'ять", "Накопичувач", "Екран", "Роздільна здатність" ],
    "Готові ПК" => [ "Процесор", "Відеокарта", "ОЗП", "Накопичувач", "Блок живлення", "Корпус" ],
    "Процесори" => [ "Сокет", "Ядра", "Потоки", "Частота", "Кеш", "Виробник" ],
    "Відеокарти" => [ "Виробник", "Об'єм пам'яті", "Тип пам'яті", "Шина", "Інтерфейс", "Охолодження" ],
    "Материнські плати" => [ "Сокет", "Чіпсет", "Форм-фактор", "Тип пам'яті", "Слоти RAM", "Кількість M.2" ],
    "Оперативна пам'ять" => [ "Тип пам'яті", "Об'єм", "Частота", "Таймінги", "Кількість планок" ],
    "Накопичувачі SSD" => [ "Форм-фактор", "Об'єм", "Інтерфейс", "Тип пам'яті", "Швидкість читання" ],
    "Монітори" => [ "Діагональ", "Тип матриці", "Роздільна здатність", "Частота оновлення", "Час відгуку" ],
    "Блоки живлення" => [ "Потужність", "Сертифікат", "Форм-фактор" ],
    "Корпуси" => [ "Форм-фактор", "Колір", "Підтримка ATX", "Матеріал" ]
  }.freeze

  AUDIENCE_FILTERS = {
    "gamers" => {
      "Процесор" => [ "Core i7", "Ryzen 7", "8+ ядер" ],
      "Оперативна пам'ять" => [ "16 GB", "32 GB" ],
      "Відеокарта" => [ "RTX 40", "RTX 30", "Radeon RX" ]
    },
    "designers" => {
      "Процесор" => [ "Core i9", "Ryzen 9" ],
      "Оперативна пам'ять" => [ "32 GB" ],
      "Відеокарта" => [ "12 GB", "24 GB" ],
      "Монітор" => [ "4K", "Retina" ]
    },
    "streamers" => {
      "Процесор" => [ "Ryzen 7", "Core i7" ],
      "Відеокарта" => [ "RTX 3060", "RTX 4070" ]
    },
    "business" => {
      "Процесор" => [ "Core i5", "Ryzen 5" ],
      "Оперативна пам'ять" => [ "8 GB", "16 GB" ],
      "Накопичувач" => [ "SSD", "1 TB" ],
      "Форм-фактор" => [ "microATX", "Mini-ITX" ]
    }
  }.freeze

  # ============================================
  # 2. ДІЯ INDEX (ФІЛЬТРАЦІЯ)
  # ============================================
  def index
    @categories = Category.all
    # Завантажуємо всі продукти в масив для фільтрації на рівні Ruby
    @products = Product.all.eager_load(:category).to_a
    @active_filters_set = params[:filters] ? params[:filters].values.flatten.to_set : Set.new
    # КРИТИЧНО: Дозволяємо параметри фільтрів перед їх використанням
    if params[:filters].present?
      params[:filters].permit!
    end

    # 1. ФІЛЬТРАЦІЯ ЗА КАТЕГОРІЄЮ
    if params[:category_id].present?
      @products = @products.select { |p| p.category_id == params[:category_id].to_i }
    end

    # 2. ПОШУК ЗА НАЗВОЮ
    if params[:query].present?
      query = params[:query].downcase
      @products = @products.select { |p| p.name.downcase.include?(query) }
    end

    # 3. ФІЛЬТРАЦІЯ ЗА ЦІНОЮ ("ВІД-ДО")
    if params[:min_price].present?
      min_price = params[:min_price].to_f
      @products = @products.select { |p| p.price >= min_price }
    end

    if params[:max_price].present?
      max_price = params[:max_price].to_f
      @products = @products.select { |p| p.price <= max_price }
    end

    # 4. ДИНАМІЧНА ФІЛЬТРАЦІЯ ЗА ХАРАКТЕРИСТИКАМИ (Чекбокси)
    if params[:category_id].present? && params[:filters].present?
      @products = filter_by_specifications(@products, params[:filters].to_h)
    end

    # 5. ГЛОБАЛЬНА ФІЛЬТРАЦІЯ ЗА АУДИТОРІЄЮ
    if params[:audience_type].present?
      @products = filter_by_audience(@products, params[:audience_type])
    end

    # 6. СОРТУВАННЯ
    case params[:sort]
    when "price_asc"
      @products = @products.sort_by { |p| p.price }
    when "price_desc"
      @products = @products.sort_by { |p| p.price }.reverse
    else
      @products = @products.sort_by { |p| p.name }
    end

    # 7. ЗБІР ФІЛЬТРІВ (КЛЮЧОВИЙ МОМЕНТ ДЛЯ VIEW)
    # *** ВИПРАВЛЕНО: Забезпечуємо ініціалізацію @all_category_filters ***
    if params[:category_id].present?
        all_products_in_category = Product.where(category_id: params[:category_id]).to_a
    else
        all_products_in_category = []
    end
    @all_category_filters = collect_available_filters(all_products_in_category)
  end

  # ============================================
  # 3. ДІЇ CRUD (ЗБЕРІГАННЯ/РЕДАГУВАННЯ)
  # ============================================
  def show; end
  def new; @product = Product.new; end
  def edit; end

  def create
    @product = Product.new(product_params)
    respond_to do |format|
      if @product.save
        format.html { redirect_to @product, notice: "Продукт успішно створено." }
      else
        @categories = Category.all
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @product.update(product_params)
        format.html { redirect_to @product, notice: "Продукт успішно оновлено.", status: :see_other }
      else
        @categories = Category.all
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @product.destroy!
    respond_to do |format|
      format.html { redirect_to products_path, notice: "Продукт успішно видалено.", status: :see_other }
      format.json { head :no_content }
    end
  end

  # ============================================
  # 4. ПРИВАТНІ/ДОПОМІЖНІ МЕТОДИ
  # ============================================
  protected
    def after_sign_in_path_for(resource)
      user_root_path
    end

  private
    # Фільтрація за обраними чекбоксами (AND/OR логіка)
    def filter_by_specifications(products, filters_hash)
      products.select do |product|
        product_specs = product.parsed_specifications

        # Перевіряємо, чи продукт відповідає УСІМ (AND) групам фільтрів
        filters_hash.all? do |filter_key, filter_values|
          values_to_check = Array(filter_values).reject(&:blank?)
          next true if values_to_check.empty?

          spec_key = filter_key.downcase.to_sym

          # Продукт проходить, якщо його значення входить в будь-яке з обраних (OR)
          product_specs.key?(spec_key) && values_to_check.include?(product_specs[spec_key])
        end
      end
    end

    # Фільтрація за аудиторією (пошук за ключовими словами у специфікаціях)
    def filter_by_audience(products, audience_type)
      required_specs = AUDIENCE_FILTERS[audience_type]
      return products unless required_specs

      products.select do |product|
        # Перевіряємо, чи продукт відповідає хоча б одній вимозі в кожній групі
        required_specs.all? do |key, values_list|
          # Якщо специфікація присутня в товарі І її значення містить хоча б одне з ключових слів
          product.specifications.downcase.include?(key.downcase) &&
          values_list.any? { |val| product.specifications.downcase.include?(val.downcase) }
        end
      end
    end

    # Збір унікальних значень для сайдбару
    def collect_available_filters(products)
      category_name = nil
      if params[:category_id].present?
        category = @categories.find { |c| c.id == params[:category_id].to_i }
        category_name = category.name if category
      end

      return {} unless category_name && FILTERABLE_KEYS.key?(category_name)

      filter_keys = FILTERABLE_KEYS[category_name]
      filters = {}

      products.each do |product|
        specs = product.parsed_specifications
        filter_keys.each do |key|
          downcased_key = key.downcase.to_sym
          if specs.key?(downcased_key)
            value = specs[downcased_key]
            filters[key] ||= Set.new
            filters[key] << value
          end
        end
      end
      filters.transform_values { |v| v.to_a.sort }
    end

    def authorize_admin!
      unless current_user.admin?
        redirect_to root_path, alert: "У вас немає прав адміністратора для виконання цієї дії."
      end
    end

    def set_product
      @product = Product.find(params[:id])
    end

    def product_params
      params.require(:product).permit(:name, :description, :price, :quantity, :category_id, :main_image, :specifications, :remote_image_url)
    end
end
