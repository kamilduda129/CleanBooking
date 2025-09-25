class CreateGiftCardTransactions < ActiveRecord::Migration[7.0]
  def change
    create_table :gift_card_transactions do |t|
      t.references :gift_card, null: false, foreign_key: true
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.integer :transaction_type, default: 0, null: false
      t.text :notes
      t.references :booking, null: true, foreign_key: true

      t.timestamps
    end

    add_index :gift_card_transactions, :transaction_type
    add_index :gift_card_transactions, :created_at
  end
end
