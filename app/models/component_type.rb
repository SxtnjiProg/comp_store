# app/models/component_type.rb

class ComponentType < ApplicationRecord
  validates :name, presence: true, uniqueness: true

  # Допоміжний метод для отримання продуктів, що належать до категорії з такою ж назвою
  def products
    Category.find_by(name: self.name)&.products || Product.none
  end
end
