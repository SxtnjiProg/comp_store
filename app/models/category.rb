# app/models/category.rb

class Category < ApplicationRecord
  # Одна категорія має багато продуктів
  has_many :products, dependent: :destroy
  def self.find_id_by_name(name)
    find_by(name: name)&.id
  end
end
