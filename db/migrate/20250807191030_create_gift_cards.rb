class CreateGiftCards < ActiveRecord::Migration[7.0]
  def change
    create_table :gift_cards do |t|
      t.references :agency, null: false, foreign_key: true
      t.string :code, null: false
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.decimal :balance, precision: 10, scale: 2, null: false, default: 0
      t.string :recipient_name, null: false
      t.string :recipient_email, null: false
      t.text :personal_message
      t.datetime :expires_at, null: false
      t.integer :status, default: 0, null: false
      t.boolean :email_sent, default: false
      t.datetime :sent_at

      t.timestamps
    end

    add_index :gift_cards, [ :agency_id, :code ], unique: true
    add_index :gift_cards, :status
    add_index :gift_cards, :expires_at
  end
end
