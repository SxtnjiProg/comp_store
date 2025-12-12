# app/controllers/builds_controller.rb

class BuildsController < ApplicationController
  # Викликаємо set_component_types для show, щоб завжди мати список типів
  before_action :set_component_types, only: [ :show, :to_cart ]

  # GET /assembly (Показ поточної збірки)
  def show
    # @build вже встановлено в application_controller
    @available_products = available_products_for_next_step(@build)
  end

  # POST /assembly/add_component
  def add_component
    component_type = ComponentType.find(params[:component_type_id])
    product = Product.find(params[:product_id])

    # Видаляємо попередній компонент цього типу, якщо він був обраний
    @build.selected_components.where(component_type: component_type).destroy_all

    # Створюємо новий обраний компонент
    @build.selected_components.create!(component_type: component_type, product: product)

    redirect_to build_path(@build), notice: "#{component_type.name} додано до збірки!"
  rescue ActiveRecord::RecordNotFound
    redirect_to build_path(@build), alert: "Помилка: Компонент або продукт не знайдено."
  end

  # DELETE /assembly/remove_component
  def remove_component
    @build.selected_components.where(component_type_id: params[:component_type_id]).destroy_all
    redirect_to build_path(@build), notice: "Компонент видалено зі збірки."
  end

  # DELETE /assembly (Видалення поточної збірки)
  def destroy
    @build.destroy
    session[:build_id] = nil
    redirect_to root_path, notice: "Нову збірку розпочато!"
  end

  # *** НОВИЙ МЕТОД: Додавання зібраного ПК до Кошика ***
  # POST /assembly/to_cart
  def to_cart
    # Перевіряємо, чи всі компоненти обрані
    if @build.selected_components.count != @component_types.count
      redirect_to build_path(@build), alert: "Будь ласка, оберіть усі компоненти перед додаванням до кошика."
      return
    end

    # Викликаємо метод, який переносить компоненти Build у Cart
    @cart.add_build_components(@build)

    # Очищуємо Build, оскільки він тепер у кошику
    @build.destroy
    session[:build_id] = nil # Очищуємо сесію, щоб створити новий Build при наступному запиті

    redirect_to cart_path, notice: "Ваша збірка успішно додана до кошика!"
  rescue => e
    Rails.logger.error "Error adding build to cart: #{e.message}"
    redirect_to build_path(@build), alert: "Помилка при додаванні збірки до кошика: #{e.message}"
  end


  private

  def set_component_types
    @component_types = ComponentType.all.order(:sort_order)
  end

  # ЛОГІКА СУМІСНОСТІ (Сокет CPU <-> Матір, Тип RAM <-> Матір)
  def available_products_for_next_step(build)
    selected_products = build.selected_components.map(&:product)

    selected_type_names = build.selected_components.map { |sc| sc.component_type.name }
    next_type = @component_types.find { |ct| !selected_type_names.include?(ct.name) }

    return Product.none.to_a unless next_type

    products = next_type.products.to_a

    # --- ПРАВИЛО 1: МАТЕРИНСЬКА ПЛАТА ---
    if next_type.name == "Материнські плати"
      cpu_comp = selected_products.find { |p| p.category.name == "Процесори" }
      if cpu_comp
        required_socket = cpu_comp.parsed_specifications[:сокет]

        if required_socket.present?
          products = products.select do |product|
            product.parsed_specifications[:сокет] == required_socket
          end
        end
      end
    end

    # --- ПРАВИЛО 2: ОПЕРАТИВНА ПАМ'ЯТЬ ---
    if next_type.name == "Оперативна пам'ять"
        mobo_comp = selected_products.find { |p| p.category.name == "Материнські плати" }
        if mobo_comp
            required_ram_type = mobo_comp.parsed_specifications[:'тип пам\'яті']

            if required_ram_type.present?
                products = products.select do |product|
                    product.parsed_specifications[:'тип пам\'яті'] == required_ram_type
                end
            end
        end
    end

    products
  end
end
