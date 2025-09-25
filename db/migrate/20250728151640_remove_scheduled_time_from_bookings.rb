class RemoveScheduledTimeFromBookings < ActiveRecord::Migration[8.0]
  def change
    remove_column :bookings, :scheduled_time, :time
  end
end
