class Review < ApplicationRecord
  # Асоціації
  belongs_to :product
  belongs_to :user

  # Валідації
  validates :rating, presence: true, numericality: { in: 1..5 }
  validates :body, presence: true, length: { minimum: 5 }
  # Гарантує, що користувач може залишити лише один відгук на один товар
  validates :user_id, uniqueness: { scope: :product_id, message: "Ви вже залишили відгук на цей товар." }

  # Корисний метод для автоматичного оновлення середнього рейтингу товару
  after_commit :update_product_average_rating, on: [:create, :update, :destroy]

  private

  def update_product_average_rating
    # Це викличе метод на моделі Product (Крок 2.1)
    product.calculate_average_rating
  end
end