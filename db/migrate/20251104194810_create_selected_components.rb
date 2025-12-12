class CreateSelectedComponents < ActiveRecord::Migration[8.0]
  def change
    create_table :selected_components do |t|
      t.references :build, null: false, foreign_key: true
      t.references :component_type, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true

      t.timestamps
    end
  end
end
