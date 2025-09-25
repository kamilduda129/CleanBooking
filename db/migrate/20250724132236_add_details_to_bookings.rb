class AddDetailsToBookings < ActiveRecord::Migration[8.0]
  def change
    add_column :bookings, :frequency_of_service, :string
    add_column :bookings, :type_of_service, :string
    add_column :bookings, :total_sq_ft, :string
    add_column :bookings, :total_bedrooms, :string
    add_column :bookings, :total_bathrooms, :string
    add_column :bookings, :dirt_code, :string
  end
end
