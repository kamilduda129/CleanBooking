class AddFieldsToCustomers < ActiveRecord::Migration[8.0]
  def change
    add_column :customers, :address, :string
    add_column :customers, :city, :string
    add_column :customers, :state, :string
    add_column :customers, :zip_code, :string
    add_column :customers, :active, :boolean
  end
end
