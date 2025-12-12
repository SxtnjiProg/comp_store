# app/models/build.rb

class Build < ApplicationRecord
  has_many :selected_components, dependent: :destroy
  belongs_to :user, optional: true
end
