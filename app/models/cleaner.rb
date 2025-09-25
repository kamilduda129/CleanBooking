class Cleaner < ApplicationRecord
  include HasObfuscatedId

  belongs_to :agency
  has_many :team_members, dependent: :destroy
  has_many :teams, through: :team_members
  has_many :bookings, dependent: :destroy

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  acts_as_tenant(:agency)

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :email, presence: true, uniqueness: { scope: :agency_id }
  validates :phone, presence: true
  validates :agency_id, presence: true
  validates :status, inclusion: { in: %w[active inactive] }, allow_nil: true
  validates :hourly_rate, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  scope :ordered, -> { order(first_name: :asc, last_name: :asc) }
  scope :active, -> { where(status: "active") }
  scope :inactive, -> { where(status: "inactive") }

  # Search scope
  scope :search, ->(query) {
    return all if query.blank?
    where("LOWER(first_name) LIKE ? OR LOWER(last_name) LIKE ? OR LOWER(email) LIKE ?",
          "%#{query.downcase}%", "%#{query.downcase}%", "%#{query.downcase}%")
  }

  # Filter by status scope
  scope :filter_by_status, ->(status) {
    return all if status.blank? || status == "all"
    where(status: status)
  }

  # Virtual attribute for full name
  def name
    [ first_name, last_name ].compact.join(" ")
  end

  def name=(full_name)
    names = full_name.split(" ", 2)
    self.first_name = names[0]
    self.last_name = names[1] if names.length > 1
  end

  def full_name
    "#{first_name} #{last_name}"
  end

  def display_name
    full_name
  end

  def status_text
    status.humanize
  end

  def initials
    [ first_name&.first, last_name&.first ].compact.join("").upcase.presence || "C"
  end

  def completed_bookings_count
    bookings.where(status: "completed").count
  end

  def total_bookings_count
    bookings.count
  end

  # Skills handling
  def skills_array
    return [] if skills.blank?
    skills.split(",").map(&:strip)
  end

  def skills_array=(skills_list)
    self.skills = skills_list.reject(&:blank?).join(", ")
  end

  # Availability handling
  def availability_hash
    return {} if availability.blank?
    JSON.parse(availability) rescue {}
  end

  def availability_hash=(availability_data)
    self.availability = availability_data.to_json
  end

  # Social links handling
  def social_links_hash
    return {} if socials.blank?
    JSON.parse(socials) rescue {}
  end

  def social_links_hash=(social_links_data)
    self.socials = social_links_data.to_json
  end

  # Full address
  def full_address
    [ address, city, state, zip_code ].compact.join(", ")
  end

  # Status badge class
  def status_badge_class
    case status
    when "active"
      "bg-green-100 text-green-800"
    when "inactive"
      "bg-gray-100 text-gray-800"
    when "suspended"
      "bg-red-100 text-red-800"
    else
      "bg-gray-100 text-gray-800"
    end
  end
end
