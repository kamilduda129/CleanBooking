class AddFieldsToCleaners < ActiveRecord::Migration[8.0]
  def change
    add_column :cleaners, :first_name, :string
    add_column :cleaners, :last_name, :string
    add_column :cleaners, :address, :string
    add_column :cleaners, :city, :string
    add_column :cleaners, :state, :string
    add_column :cleaners, :zip_code, :string
    add_column :cleaners, :hourly_rate, :decimal
    add_column :cleaners, :skills, :text
    add_column :cleaners, :availability, :text
  end
end
