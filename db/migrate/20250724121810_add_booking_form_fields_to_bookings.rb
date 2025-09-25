class AddBookingFormFieldsToBookings < ActiveRecord::Migration[8.0]
  def change
    add_column :bookings, :checklist, :string
    add_column :bookings, :duration, :string
    add_column :bookings, :assignment_type, :string
    add_column :bookings, :team_id, :integer
    add_column :bookings, :discount_code, :string
    add_column :bookings, :price_adjustment, :decimal
    add_column :bookings, :price_final, :decimal
    add_column :bookings, :price_adjustment_comment, :text
    add_column :bookings, :tip, :decimal
    add_column :bookings, :payment_method, :string
    add_column :bookings, :extras, :text
  end
end
