# app/models/user.rb

class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :reviews, dependent: :destroy
  # Зв'язок із замовленнями
  has_many :orders, dependent: :destroy

  # Зв'язок із збірками ПК (для конструктора)
  has_many :builds, dependent: :destroy

  # Не забуваємо, що у тебе є поле admin:boolean у базі
  def admin?
    admin || false
  end
end
