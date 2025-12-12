class CreateComponentTypes < ActiveRecord::Migration[8.0]
  def change
    create_table :component_types do |t|
      t.string :name
      t.integer :sort_order

      t.timestamps
    end
  end
end
