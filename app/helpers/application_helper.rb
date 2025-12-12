# app/helpers/application_helper.rb

module ApplicationHelper
  # Повертає об'єкт кошика (який був встановлений у ApplicationController)
  def current_cart
    @cart
  end
end
