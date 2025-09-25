class AddAddressFieldsToBookings < ActiveRecord::Migration[8.0]
  def change
    add_column :bookings, :where_address, :string
    add_column :bookings, :where_city, :string
    add_column :bookings, :where_state, :string
    add_column :bookings, :where_zip, :string
    add_column :bookings, :where_phone, :string
  end
end
