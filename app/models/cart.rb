# app/models/cart.rb
class Cart < ApplicationRecord
  has_many :line_items, dependent: :destroy
  belongs_to :user, optional: true  # optional: true, бо спочатку може бути гість
  def add_build_components(build)
    build.selected_components.each do |comp|
      # Перевіряємо, чи продукт вже є в кошику, щоб уникнути дублікатів
      current_item = line_items.find_by(product_id: comp.product_id)

      if current_item
        # Якщо вже є, збільшуємо кількість
        current_item.quantity += 1
        current_item.save!
      else
        # Інакше створюємо нову позицію
        line_items.create!(
          product_id: comp.product_id,
          quantity: 1 # Компонент додається як 1 шт.
        )
      end
    end
  end
end
