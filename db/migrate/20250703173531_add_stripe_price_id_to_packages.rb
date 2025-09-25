class AddStripePriceIdToPackages < ActiveRecord::Migration[8.0]
  def change
    add_column :packages, :stripe_price_id, :string
    add_index :packages, :stripe_price_id
  end
end
