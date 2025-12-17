class Product < ApplicationRecord
  has_one_attached :main_image

  # *** ДОДАНО: Віртуальний атрибут для завантаження по URL ***
  # Цей атрибут не зберігається в базі даних, але використовується для прийому даних з форми.
  attr_accessor :remote_image_url

  # *** АСОЦІАЦІЇ ***

  # 1. Зв'язок із позиціями кошика/замовлення
  has_many :line_items, dependent: :destroy

  # 2. Зв'язок із вибраними компонентами (для конструктора ПК)
  has_many :selected_components, dependent: :destroy

  # 3. Зв'язок із відгуками (НОВЕ)
  has_many :reviews, dependent: :destroy # При видаленні товару видаляються всі пов'язані відгуки

  belongs_to :category

  # *** ВАЛІДАЦІЇ ***

  # Додаємо валідацію до фактичного Active Storage вкладення
  validates :main_image, content_type: [ "image/png", "image/jpeg", "image/webp" ],
                         size: { less_than: 5.megabytes },
                         # Дозволяємо, якщо :remote_image_url заповнений, але самої картинки ще немає
                         if: -> { remote_image_url.blank? && main_image.attached? }

  # Базові валідації
  validates :category, presence: true
  validates :name, presence: true, length: { maximum: 100 }
  validates :price, presence: true, numericality: { greater_than: 0 }


  # *** МЕТОДИ ДЛЯ ВІДГУКІВ ТА РЕЙТИНГУ (НОВЕ) ***

  # Розраховує середній рейтинг "на льоту"
  def average_rating
    # Використовуємо .to_f для отримання десяткового числа і round(1) для округлення
    reviews.average(:rating).to_f.round(1)
  end

  # Метод для оновлення кешованого рейтингу (викликається з моделі Review)
  # *Примітка: Для кешування потрібно додати стовпець `average_rating` до таблиці `products`
  # за допомогою міграції.*
  def calculate_average_rating
    # Приклад для кешування (якщо ви додали стовпець `average_rating`):
    # update_column(:average_rating, average_rating) 
    nil
  end

  # *** ЛОГІКА ОБРОБКИ remote_image_url ***

  # Хук: викликаємо метод перед валідацією, якщо URL присутній
  before_validation :download_remote_image, if: :remote_image_url_present?

  # Метод для парсингу специфікацій у хеш
  def parsed_specifications
    return {} unless specifications.present?

    specs = {}
    specifications.split("\n").each do |line|
      key, value = line.split(":", 2).map(&:strip)
      specs[key.downcase.to_sym] = value if key.present? && value.present?
    end
    specs
  end

  private

  # Перевіряє, чи було надано URL для завантаження
  def remote_image_url_present?
    remote_image_url.present?
  end

  # Завантажує зображення з вказаного URL і прикріплює його до main_image
  def download_remote_image
    # Потрібен `open-uri` для завантаження файлу
    require "open-uri"

    # Використовуємо `URI.open` для завантаження
    begin
      downloaded_image = URI.open(remote_image_url, "User-Agent" => "Ruby/#{RUBY_VERSION}")

      # Прикріплюємо файл. Використовуємо File.basename для визначення імені файлу.
      self.main_image.attach(
        io: downloaded_image,
        filename: File.basename(URI.parse(remote_image_url).path)
      )
    rescue => e
      # Якщо виникає помилка (недійсний URL, файл недоступний), додаємо її до помилок моделі
      errors.add(:remote_image_url, "Недійсний або недоступний URL зображення: #{e.message}")
    end
  end
end