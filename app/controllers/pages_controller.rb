# app/controllers/pages_controller.rb

class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :index ]

  def index
    # Встановлюємо коректні ID категорій для навігації
    @cpu_id = Category.find_id_by_name("Процесори")
    @gpu_id = Category.find_id_by_name("Відеокарти")
    @ram_id = Category.find_id_by_name("Оперативна пам’ять")
    @mobo_id = Category.find_id_by_name("Материнські плати")
  end
end
