# app/models/line_item.rb

class LineItem < ApplicationRecord
  belongs_to :product
  belongs_to :cart

  # Встановлюємо значення за замовчуванням для кількості
  validates :quantity, numericality: { greater_than_or_equal_to: 1 }
  after_initialize :set_default_quantity, if: :new_record?

  private

  def set_default_quantity
    self.quantity ||= 1
  end
end
