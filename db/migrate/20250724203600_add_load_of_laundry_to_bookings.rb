class AddLoadOfLaundryToBookings < ActiveRecord::Migration[8.0]
  def change
    add_column :bookings, :load_of_laundry, :string
  end
end
