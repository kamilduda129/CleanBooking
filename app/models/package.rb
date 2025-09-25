class Package < ApplicationRecord
  include HasObfuscatedId

  enum :status, { active: "active", hidden: "hidden", archived: "archived" }

  validates :name, presence: true, uniqueness: true
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :is_featured, inclusion: { in: [ true, false ] }
  validates :duration, presence: true
  validates :status, inclusion: { in: %w[active hidden archived] }

  scope :active, -> { where(status: "active") }
  scope :hidden, -> { where(status: "hidden") }
  scope :archived, -> { where(status: "archived") }
  scope :featured, -> { where(is_featured: true) }

  # Search scope
  scope :search,
        ->(query) do
          return all if query.blank?

          where(
            "LOWER(name) LIKE LOWER(?) OR LOWER(description) LIKE LOWER(?) OR LOWER(status) LIKE LOWER(?)",
            "%#{query}%",
            "%#{query}%",
            "%#{query}%"
          )
        end

  # Soft delete
  def archive!
    update!(status: "archived")
  end

  def restore!
    update!(status: "active")
  end

  def archived?
    status == "archived"
  end

  # Feature matrix helpers
  def feature_matrix
    super || {}
  end

  def feature_matrix=(value)
    if value.is_a?(String)
      super(JSON.parse(value))
    else
      super(value)
    end
  rescue JSON::ParserError
    errors.add(:feature_matrix, "Invalid JSON format")
  end

  # Display helpers
  def status_badge_class
    if is_featured?
      "bg-green-100 text-green-700"
    else
      "bg-gray-100 text-gray-700"
    end
  end

  def display_price
    price
  end

  def display_duration
    case duration
    when "week"
      "Weekly"
    when "month"
      "Monthly"
    when "year"
      "Yearly"
    else
      duration
    end
  end

  def stripe_price_id
    # Get the Stripe price ID for this package
    return nil unless stripe_product_id

    begin
      prices =
        Stripe::Price.list(product: stripe_product_id, active: true, limit: 1)
      prices.data.first&.id
    rescue Stripe::StripeError => e
      Rails.logger.error "Stripe error getting price ID: #{e.message}"
      nil
    end
  end

  def stripe_price
    # Get the full Stripe price object
    return nil unless stripe_price_id

    begin
      Stripe::Price.retrieve(stripe_price_id)
    rescue Stripe::StripeError => e
      Rails.logger.error "Stripe error getting price: #{e.message}"
      nil
    end
  end

  # Check if package can be safely deleted
  def can_be_deleted?
    Agency.where(package_id: id).count == 0
  end

  # Get agencies using this package
  def agencies_using_package
    Agency.where(package_id: id)
  end

  # Get count of agencies using this package
  def agencies_count
    agencies_using_package.count
  end
end
