class Booking < ApplicationRecord
  include HasObfuscatedId

  belongs_to :agency
  belongs_to :customer
  belongs_to :service
  belongs_to :cleaner
  belongs_to :team, optional: true

  attr_accessor :customer_email, :customer_first_name, :customer_last_name

  validates :frequency_of_service, :type_of_service, :total_sq_ft, :total_bedrooms, :total_bathrooms, :dirt_code, presence: true
end
