class RemoveWeeklyFieldsFromPackages < ActiveRecord::Migration[8.0]
  def change
    remove_column :packages, :weekly_price, :decimal
    remove_column :packages, :stripe_price_id_weekly, :string
  end
end
