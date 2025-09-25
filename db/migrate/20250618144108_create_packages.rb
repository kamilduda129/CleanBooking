class CreatePackages < ActiveRecord::Migration[8.0]
  def change
    create_table :packages do |t|
      t.string :name
      t.string :stripe_price_id_monthly
      t.string :stripe_price_id_annual
      t.decimal :monthly_price
      t.decimal :annual_price
      t.json :feature_matrix
      t.string :status

      t.timestamps
    end
  end
end
