class AdminUser < ApplicationRecord
  include HasObfuscatedId

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  belongs_to :agency, optional: true

  # Validations
  validates :email, presence: true, uniqueness: true
  validates :name, presence: true
  validates :phone, format: { with: /\A[\d\s\(\)\-\+\.]+\z/, message: "must be a valid phone number" }, allow_blank: true
  validates :status, inclusion: { in: %w[active inactive suspended] }

  scope :active, -> { where(status: "active") }
  scope :inactive, -> { where(status: "inactive") }
  scope :suspended, -> { where(status: "suspended") }

  # Search scope
  scope :search, ->(query) {
    return all if query.blank?
    where("name ILIKE ? OR email ILIKE ?", "%#{query}%", "%#{query}%")
  }

  # Filter by status scope
  scope :filter_by_status, ->(status) {
    return all if status.blank? || status == "all"
    where(status: status)
  }

  # Callbacks
  before_create :set_default_status

  attr_accessor :skip_password_validation, :avatar

  # Explicitly define phone attribute to ensure it's recognized
  def phone
    self[:phone]
  end

  def phone=(value)
    self[:phone] = value
  end

  def password_required?
    return false if skip_password_validation
    super
  end

  # Role methods
  def has_role?(role_name)
    role == role_name
  end

  def has_any_role?
    role.present?
  end

  def assign_role(role_name)
    update(role: role_name)
  end

  def role_name
    role
  end

  def super_admin?
    has_role?("Super-Admin")
  end

  def can_manage_roles?
    super_admin?
  end

  def can_manage_admin_users?
    super_admin?
  end

  def can_manage_agencies?
    super_admin?
  end

  def can_manage_packages?
    super_admin?
  end

  def can_view_payments?
    super_admin?
  end

  def can_view_analytics?
    super_admin?
  end

  def status_badge_class
    case status
    when "active"
      "bg-green-100 text-green-700"
    when "inactive"
      "bg-gray-100 text-gray-700"
    when "suspended"
      "bg-red-100 text-red-700"

    end
  end

  def role_names
    roles.pluck(:name).join(", ")
  end

  def role_count
    roles.count
  end

  private

  def set_default_status
    self.status ||= "active"
  end
end
