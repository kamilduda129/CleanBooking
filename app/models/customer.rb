class Customer < ApplicationRecord
  include HasObfuscatedId

  belongs_to :agency
  has_many :bookings, dependent: :destroy
  acts_as_tenant(:agency)

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Override Devise's password validation
  def password_required?
    # Password is required for new records
    return true if new_record?

    # Password is required if password or password_confirmation is provided
    password.present? || password_confirmation.present?
  end

  # Validations
  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :email, presence: true, uniqueness: { scope: :agency_id }

  # Scopes
  scope :active, -> { where(active: true) }

  # Search scope
  scope :search, ->(query) {
    if query.present?
      where("first_name ILIKE ? OR last_name ILIKE ? OR email ILIKE ? OR phone ILIKE ?",
            "%#{query}%", "%#{query}%", "%#{query}%", "%#{query}%")
    end
  }

  # Status filter scope
  scope :filter_by_status, ->(status) {
    case status
    when "active"
      where(active: true)
    when "inactive"
      where(active: false)
    else
      all
    end
  }

  # Instance methods
  def active?
    active == true
  end

  def full_name
    "#{first_name} #{last_name}".strip
  end

  def display_name
    full_name.presence || email
  end

  # Handle preferences as JSON
  def preferences
    return [] if self[:preferences].blank?
    JSON.parse(self[:preferences]) rescue []
  end

  def preferences=(value)
    self[:preferences] = value.is_a?(Array) ? value.to_json : value
  end

  # Virtual attribute for file upload
  attr_accessor :avatar

  # Customer analytics methods
  def self.recurring_customers(agency, start_date = nil)
    query = agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) > 1")
    query = query.where("customers.created_at >= ?", start_date) if start_date
    query.count.count
  end

  def self.first_time_clients(agency, start_date = nil)
    query = agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) = 1")
    query = query.where("customers.created_at >= ?", start_date) if start_date
    query.count.count
  end

  def self.churned_customers(agency, start_date = nil)
    ninety_days_ago = Time.zone.now - 90.days
    query = agency.customers.joins(:bookings).where("bookings.scheduled_date < ?", ninety_days_ago)
    query = query.where("customers.created_at >= ?", start_date) if start_date
    query.distinct.count
  end

  def self.qualified_leads(agency, start_date = nil)
    query = agency.customers.joins(:bookings).distinct
    query = query.where("customers.created_at >= ?", start_date) if start_date
    query.count
  end
end
