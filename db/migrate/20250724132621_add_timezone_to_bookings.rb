class AddTimezoneToBookings < ActiveRecord::Migration[8.0]
  def change
    add_column :bookings, :timezone, :string
  end
end
