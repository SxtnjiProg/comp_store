# app/models/selected_component.rb

class SelectedComponent < ApplicationRecord
  belongs_to :build
  belongs_to :component_type
  belongs_to :product
end
