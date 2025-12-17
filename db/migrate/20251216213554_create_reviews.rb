class CreateReviews < ActiveRecord::Migration[7.1]
  def change
    create_table :reviews do |t|
      # Зв'язок з товаром (Product)
      t.references :product, null: false, foreign_key: true
      # Зв'язок з користувачем (User)
      t.references :user, null: false, foreign_key: true
      # Рейтинг (наприклад, від 1 до 5)
      t.integer :rating, null: false
      # Текст відгуку
      t.text :body

      t.timestamps
    end
    # Додатково: додамо індекс для унікальності відгуку користувача на товар (один відгук на товар)
    add_index :reviews, [:product_id, :user_id], unique: true
  end
end