class CreatePurchases < ActiveRecord::Migration[8.0]
  def change
    create_table :purchases do |t|
      t.references :user, null: false, foreign_key: true
      t.string :agency_name
      t.string :plan_name
      t.string :subdomain
      t.integer :amount

      t.timestamps
    end
  end
end
