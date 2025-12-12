class AddPaymentTransactionIdToOrders < ActiveRecord::Migration[8.0]
  def change
    add_column :orders, :payment_transaction_id, :bigint
    add_index :orders, :payment_transaction_id
  end
end
