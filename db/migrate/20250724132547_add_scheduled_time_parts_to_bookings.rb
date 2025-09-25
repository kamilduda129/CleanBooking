class AddScheduledTimePartsToBookings < ActiveRecord::Migration[8.0]
  def change
    add_column :bookings, :scheduled_hour, :string
    add_column :bookings, :scheduled_minute, :string
    add_column :bookings, :scheduled_period, :string
  end
end
