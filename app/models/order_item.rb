# app/models/order_item.rb

class OrderItem < ApplicationRecord
  belongs_to :order
end
