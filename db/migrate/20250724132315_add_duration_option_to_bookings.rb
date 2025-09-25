class AddDurationOptionToBookings < ActiveRecord::Migration[8.0]
  def change
    add_column :bookings, :duration_option, :string
  end
end
