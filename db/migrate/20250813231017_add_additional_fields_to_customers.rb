class AddAdditionalFieldsToCustomers < ActiveRecord::Migration[8.0]
  def change
    add_column :customers, :notes, :text
    add_column :customers, :preferred_contact, :string
    add_column :customers, :preferences, :text
    add_column :customers, :avatar_url, :string
  end
end
