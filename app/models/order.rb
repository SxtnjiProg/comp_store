# app/models/order.rb

class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy

  # *** ФІНАЛЬНО ВИПРАВЛЕНО: Використовуємо більш явний синтаксис enum :status ***
  enum :status, { new_order: 0, processing: 1, shipped: 2, completed: 3, cancelled: 4 }

  validates :name, presence: true
  validates :phone, presence: true
  validates :address, presence: true
  validates :total, presence: true, numericality: { greater_than: 0 }

  # Метод для перенесення товарів з кошика до замовлення
  def add_line_items_from_cart(cart)
    cart.line_items.each do |item|
      order_items.create!(
        product_name: item.product.name,
        product_price: item.product.price,
        quantity: item.quantity
      )
    end
  end
end
