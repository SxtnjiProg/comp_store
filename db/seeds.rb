# db/seeds.rb

require 'open-uri'
require 'json'

# --- 1. ОЧИЩЕННЯ ТА БАЗОВІ ЗМІННІ ---
puts "Очищення бази даних..."
Product.destroy_all
Category.destroy_all
ComponentType.destroy_all

# Створення користувача-адміністратора (якщо не існує)
unless User.find_by(email: 'admin@compstore.com')
  User.create!(
    email: 'admin@compstore.com',
    password: 'password123',
    password_confirmation: 'password123',
    name: 'Admin User',
    admin: true
  )
  puts "-> Створено адміністратора."
end


# --- 2. СТВОРЕННЯ КАТЕГОРІЙ (Обов'язково для фільтрів) ---
categories = [
  'Процесори', 'Материнські плати', 'Оперативна пам\'ять', 'Відеокарти',
  'Ноутбуки', 'Накопичувачі SSD', 'Монітори', 'Блоки живлення', 'Корпуси'
]

category_objects = {}
categories.each do |name|
  category_objects[name] = Category.find_or_create_by!(name: name)
end
puts "-> Створено #{Category.count} категорій."


# --- 3. СТВОРЕННЯ ТИПІВ КОМПОНЕНТІВ (Для конструктора ПК) ---
component_types = [
  { name: 'Процесор', sort_order: 1 },
  { name: 'Материнська плата', sort_order: 2 },
  { name: 'Оперативна пам\'ять', sort_order: 3 },
  { name: 'Відеокарта', sort_order: 4 },
  { name: 'Блок живлення', sort_order: 5 },
  { name: 'Корпус', sort_order: 6 }
]
component_types.each { |attrs| ComponentType.find_or_create_by!(attrs) }
puts "-> Створено типи компонентів для збірки ПК."


# --- 4. ДАНІ ТОВАРІВ ---
PRODUCTS_DATA = [
  # Ноутбуки (Тест Audiences)
  {
    cat: 'Ноутбуки', name: "Lenovo LOQ 15IAX9 (Business)", price: 35000, quantity: 10,
    desc: "Ноутбук для роботи та базових ігор. Має велику оперативну пам'ять.",
    image_url: "https://content2.rozetka.com.ua/goods/images/big/37417447694.jpg",
    specs: [
      "Марка: Lenovo", "Процесор: Intel Core i5-12450HX", "Відеокарта: RTX 3050 6 GB",
      "Оперативна пам'ять: 16 GB DDR5", "Накопичувач: SSD 512 GB", "Екран: 15.6\" IPS", "Роздільна здатність: Full HD"
    ]
  },
  {
    cat: 'Ноутбуки', name: "ASUS TUF Gaming F16 (Gamers)", price: 45000, quantity: 5,
    desc: "Потужний ігровий ноутбук для високих налаштувань.",
    image_url: "https://content1.rozetka.com.ua/goods/images/big/32617984870.jpg",
    specs: [
      "Марка: ASUS", "Процесор: Intel Core i7-12650H", "Відеокарта: RTX 4070 8 GB",
      "Оперативна пам'ять: 32 GB DDR5", "Накопичувач: SSD 1 TB", "Екран: 16\" IPS", "Роздільна здатність: QHD"
    ]
  },

  # Процесори (Тест Socket/Audiences)
  {
    cat: 'Процесори', name: 'Intel Core i9-14900K (LGA 1700)', price: 22000.00, quantity: 5,
    desc: 'Флагманський процесор для дизайну та рендерингу (Designers).',
    image_url: "https://content.rozetka.com.ua/goods/images/big/364210643.jpg",
    specs: [
      "Сокет: LGA 1700", "Ядра: 24", "Потоки: 32", "Частота: 3.2 GHz", "Кеш: 36 MB", "Виробник: Intel"
    ]
  },
  {
    cat: 'Процесори', name: 'AMD Ryzen 7 7700X (AM5)', price: 11500.00, quantity: 10,
    desc: 'Процесор 8+ ядер для геймінгу та стрімінгу (Gamers).',
    image_url: "https://content2.rozetka.com.ua/goods/images/big/284163980.jpg",
    specs: [
      "Сокет: AM5", "Ядра: 8", "Потоки: 16", "Частота: 4.5 GHz", "Кеш: 32 MB", "Виробник: AMD"
    ]
  },

  # Материнські Плати (Тест Socket)
  {
    cat: 'Материнські плати', name: 'ASUS ROG STRIX B650E-F (DDR5)', price: 12000.00, quantity: 8,
    desc: 'Преміальна материнська плата під AMD Ryzen 7000.',
    image_url: "https://content1.rozetka.com.ua/goods/images/big/324125740.jpg",
    specs: [
      "Сокет: AM5", "Чіпсет: B650", "Тип пам'яті: DDR5", "Форм-фактор: ATX"
    ]
  },
  {
    cat: 'Материнські плати', name: 'MSI PRO B760-P (DDR4)', price: 6500.00, quantity: 12,
    desc: 'Надійна плата для Intel 12/13/14 поколінь.',
    image_url: "https://content.rozetka.com.ua/goods/images/big/308253160.jpg",
    specs: [
      "Сокет: LGA 1700", "Чіпсет: B760", "Тип пам'яті: DDR4", "Форм-фактор: ATX"
    ]
  },

  # Оперативна Пам'ять (Тест RAM Type)
  {
    cat: 'Оперативна пам\'ять', name: 'Kingston Fury Beast 32GB DDR5', price: 5900.00, quantity: 20,
    desc: 'Швидкий комплект RAM для нових систем.',
    image_url: "https://content2.rozetka.com.ua/goods/images/big/292850942.jpg",
    specs: [
      "Тип пам'яті: DDR5", "Об'єм: 32 GB", "Частота: 6000 MHz"
    ]
  },
  {
    cat: 'Оперативна пам\'ять', name: 'Corsair Vengeance 16GB DDR4', price: 2800.00, quantity: 30,
    desc: 'Стандартний набір DDR4 для старих та бюджетних систем (Business).',
    image_url: "https://content.rozetka.com.ua/goods/images/big/24434241.jpg",
    specs: [
      "Тип пам'яті: DDR4", "Об'єм: 16 GB", "Частота: 3200 MHz"
    ]
  },

  # Корпуси (Тест Form-Factor)
  {
    cat: 'Корпуси', name: 'NZXT H5 Flow (ATX)', price: 3200.00, quantity: 10,
    desc: 'Популярний корпус із відмінною продувністю.',
    image_url: "https://content1.rozetka.com.ua/goods/images/big/312061266.jpg",
    specs: [
      "Форм-фактор: Mid Tower", "Колір: Black", "Підтримка ATX: Так", "Матеріал: Steel"
    ]
  },
  {
    cat: 'Корпуси', name: 'Chieftec UNI BX-02B (Mini-ITX)', price: 1800.00, quantity: 15,
    desc: 'Компактний корпус для робочих станцій (Business).',
    image_url: "https://content1.rozetka.com.ua/goods/images/big/277024185.jpg",
    specs: [
      "Форм-фактор: Mini-ITX", "Колір: Black", "Підтримка ATX: Ні", "Матеріал: Aluminum"
    ]
  }
]

# === Вставка товарів + завантаження зображень ===
PRODUCTS_DATA.each do |p|
  category = category_objects[p[:cat]]
  next unless category

  product = Product.find_or_create_by!(name: p[:name], category: category) do |prod|
    prod.price = p[:price]
    prod.quantity = p[:quantity]
    prod.description = p[:desc]
    # Зберігаємо specs у вигляді string (Ключ: Значення\n)
    prod.specifications = p[:specs].map { |k, v| "#{k}: #{v}" }.join("\n")
  end

  # Завантажуємо зображення, якщо ще немає
  if p[:image_url].present? && !product.main_image.attached?
    begin
      downloaded_image = URI.open(p[:image_url], "User-Agent" => "Ruby/#{RUBY_VERSION}")
      product.main_image.attach(
        io: downloaded_image,
        filename: "#{product.name.parameterize}.jpg",
        content_type: downloaded_image.content_type
      )
      puts "Зображення додано: #{product.name}"
    rescue => e
      puts "Помилка завантаження зображення для #{product.name}: #{e.message}"
    end
  end
end

puts "\n--- ФІНАЛЬНИЙ ПІДСУМОК ---"
puts "База даних наповнена. Кількість продуктів: #{Product.count}"
