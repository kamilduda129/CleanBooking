class FixPackagesTableSchema < ActiveRecord::Migration[8.0]
  def change
    remove_column :packages, :stripe_price_id_monthly, :string if column_exists?(:packages, :stripe_price_id_monthly)
    remove_column :packages, :stripe_price_id_annual, :string if column_exists?(:packages, :stripe_price_id_annual)
    remove_column :packages, :monthly_price, :decimal if column_exists?(:packages, :monthly_price)
    remove_column :packages, :annual_price, :decimal if column_exists?(:packages, :annual_price)

    add_column :packages, :price, :decimal unless column_exists?(:packages, :price)
    add_column :packages, :duration, :string unless column_exists?(:packages, :duration)
    add_column :packages, :stripe_product_id, :string unless column_exists?(:packages, :stripe_product_id)
  end
end
