class CreateBookings < ActiveRecord::Migration[8.0]
  def change
    create_table :bookings do |t|
      t.references :agency, null: false, foreign_key: true
      t.references :customer, null: false, foreign_key: true
      t.references :service, null: false, foreign_key: true
      t.references :cleaner, null: false, foreign_key: true
      t.date :scheduled_date
      t.time :scheduled_time
      t.string :status
      t.decimal :total_price

      t.timestamps
    end
  end
end
