class CreateDiscounts < ActiveRecord::Migration[7.0]
  def change
    create_table :discounts do |t|
      t.references :agency, null: false, foreign_key: true
      t.string :code, null: false
      t.string :description
      t.string :discount_type, null: false, default: 'percentage'
      t.decimal :discount_value, precision: 10, scale: 2, null: false
      t.decimal :minimum_purchase_amount, precision: 10, scale: 2, default: 0.0
      t.integer :total_usage_limit
      t.integer :usage_limit_per_customer, null: false, default: 1
      t.integer :usage_count, default: 0
      t.boolean :first_time_customers_only, default: false
      t.datetime :starts_at
      t.datetime :expires_at
      t.string :status, default: 'active'
      t.jsonb :applicable_services, default: []
      t.boolean :exclude_sale_services, default: false
      t.boolean :apply_to_all_services, default: true

      t.timestamps
    end

    add_index :discounts, [ :agency_id, :code ], unique: true
    add_index :discounts, :status
    add_index :discounts, :expires_at
  end
end
