class CreateOrders < ActiveRecord::Migration[7.0]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :phone, null: false
      t.string :address, null: false
      t.decimal :total, precision: 10, scale: 2, null: false
      t.integer :status, default: 0, null: false
      t.string :payment_transaction_id
      t.string :payment_method
      t.timestamps
    end
  end
end
