class Role < ApplicationRecord
  include HasObfuscatedId

  has_many :admin_user_roles, dependent: :destroy
  has_many :admin_users, through: :admin_user_roles

  validates :name, presence: true, uniqueness: true
  validates :is_preset, inclusion: { in: [ true, false ] }

  scope :preset, -> { where(is_preset: true) }
  scope :custom, -> { where(is_preset: false) }
  scope :active, -> { where(is_preset: true).or(custom) }

  # Permission matrix - defines all available permissions
  PERMISSIONS = {
    # Agency Management
    agencies: {
      view: "View agencies",
      create: "Create agencies",
      edit: "Edit agencies",
      delete: "Delete agencies",
      impersonate: "Impersonate agencies"
    },
    # Package Management
    packages: {
      view: "View packages",
      create: "Create packages",
      edit: "Edit packages",
      delete: "Delete packages"
    },
    # Role Management
    roles: {
      view: "View roles",
      create: "Create roles",
      edit: "Edit roles",
      delete: "Delete roles"
    },
    # Admin User Management
    admin_users: {
      view: "View admin users",
      create: "Create admin users",
      edit: "Edit admin users",
      delete: "Delete admin users"
    },
    # Payment Management
    payments: {
      view: "View payments",
      refund: "Refund payments"
    },
    # System Settings
    settings: {
      view: "View system settings",
      edit: "Edit system settings"
    },
    # Analytics & Reports
    analytics: {
      view: "View analytics",
      export: "Export reports"
    }
  }.freeze

  # Preset roles with their permissions
  PRESET_ROLES = {
    "Super-Admin" => {
      description: "Full system access with all permissions",
      permissions: PERMISSIONS.keys.map { |category|
        PERMISSIONS[category].keys.map { |permission| "#{category}:#{permission}" }
      }.flatten
    },
    "Finance" => {
      description: "Access to financial data and payment management",
      permissions: [
        "agencies:view",
        "packages:view",
        "payments:view",
        "payments:refund",
        "analytics:view",
        "analytics:export"
      ]
    },
    "Support" => {
      description: "Customer support with limited admin access",
      permissions: [
        "agencies:view",
        "agencies:edit",
        "agencies:impersonate",
        "packages:view",
        "payments:view"
      ]
    },
    "Read-Only" => {
      description: "View-only access to system data",
      permissions: [
        "agencies:view",
        "packages:view",
        "payments:view",
        "analytics:view"
      ]
    }
  }.freeze

  # Initialize permissions as empty hash if nil
  def permissions
    super || {}
  end

  # Check if role has a specific permission
  def has_permission?(permission)
    permissions.include?(permission.to_s)
  end

  # Check if role has any permission in a category
  def has_category_permission?(category)
    PERMISSIONS[category.to_sym]&.keys&.any? { |permission| has_permission?("#{category}:#{permission}") }
  end

  # Add a permission to the role
  def add_permission(permission)
    permissions[permission.to_s] = true
    save!
  end

  # Remove a permission from the role
  def remove_permission(permission)
    permissions.delete(permission.to_s)
    save!
  end

  # Get all permissions for this role grouped by category
  def permissions_by_category
    grouped = {}
    permissions.keys.each do |permission|
      category, action = permission.split(":")
      grouped[category] ||= []
      grouped[category] << action
    end
    grouped
  end

  # Check if role can be deleted (only custom roles can be deleted)
  def can_be_deleted?
    !is_preset && admin_users.count == 0
  end

  # Get count of admin users using this role
  def admin_users_count
    admin_users.count
  end

  # Display helpers
  def status_badge_class
    if is_preset
      "bg-blue-100 text-blue-900"
    else
      "bg-green-100 text-green-900"

    end
  end

  def status_text
    is_preset ? "Preset" : "Custom"
  end

  def display_permissions
    return [] if permissions.blank?

    permission_display_names = {
      # Dashboard
      "dashboard:view" => "View Dashboard",

      # Agencies
      "agencies:view" => "View Agencies",
      "agencies:create" => "Create Agencies",
      "agencies:edit" => "Manage Agencies",
      "agencies:delete" => "Delete Agencies",
      "agencies:impersonate" => "Impersonate Agencies",

      # Packages
      "packages:view" => "View Packages",
      "packages:create" => "Create Packages",
      "packages:edit" => "Manage Packages",
      "packages:delete" => "Delete Packages",

      # Roles
      "roles:view" => "View Roles",
      "roles:create" => "Create Roles",
      "roles:edit" => "Manage Roles",
      "roles:delete" => "Delete Roles",

      # Admin Users
      "admin_users:view" => "View Users",
      "admin_users:create" => "Create Users",
      "admin_users:edit" => "Manage Users",
      "admin_users:delete" => "Delete Users",

      # Payments
      "payments:view" => "View Payments",
      "payments:refund" => "Refund Payments",

      # Settings
      "settings:view" => "View Settings",
      "settings:edit" => "Manage Settings",

      # Analytics
      "analytics:view" => "View Analytics",
      "analytics:export" => "Export Reports"
    }

    active_permissions = permissions.select { |key, value| value == true }.keys

    active_permissions.map { |key| permission_display_names[key] || key }.compact
  end

  # Class methods
  class << self
    # Create preset roles if they don't exist
    def create_preset_roles
      PRESET_ROLES.each do |name, config|
        find_or_create_by(name: name) do |role|
          role.description = config[:description]
          role.permissions = config[:permissions].index_with { |_| true }
          role.is_preset = true
        end
      end
    end

    # Get all permissions grouped by category
    def all_permissions_by_category
      PERMISSIONS
    end

    # Get flat list of all permissions
    def all_permissions
      PERMISSIONS.map { |category, permissions|
        permissions.keys.map { |permission| "#{category}:#{permission}" }
      }.flatten
    end
  end
end
