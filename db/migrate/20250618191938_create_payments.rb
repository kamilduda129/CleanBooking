class CreatePayments < ActiveRecord::Migration[8.0]
  def change
    create_table :payments do |t|
      t.references :agency, null: false, foreign_key: true
      t.string :stripe_payment_id
      t.integer :amount
      t.string :currency
      t.string :status
      t.datetime :paid_at

      t.timestamps
    end
  end
end
