class Agency < ApplicationRecord
  include HasObfuscatedId

  has_many :agency_admins, dependent: :destroy
  has_many :admin_users, dependent: :destroy
  has_many :bookings, dependent: :destroy
  has_many :services, dependent: :destroy
  has_many :cleaners, dependent: :destroy
  has_many :discounts, dependent: :destroy
  has_many :gift_cards, dependent: :destroy
  has_many :customers, dependent: :destroy
  has_many :payments, dependent: :destroy
  has_many :teams, dependent: :destroy
  has_many :api_keys, dependent: :destroy
  has_many :pricing_parameters, dependent: :destroy
  belongs_to :package, optional: true

  validates :name, presence: true
  validates :owner_email,
            presence: true,
            format: {
              with: URI::MailTo::EMAIL_REGEXP
            }
  validates :subdomain, presence: true, uniqueness: true

  scope :active, -> { where(subscription_status: "active") }
  scope :trialing, -> { where(subscription_status: "trialing") }
  scope :past_due, -> { where(subscription_status: "past_due") }
  scope :canceled, -> { where(subscription_status: "canceled") }

  def status
    case subscription_status&.downcase
    when "active"
      "Active"
    when "trialing"
      "Trial"
    when "past_due"
      "Past Due"
    when "canceled"
      "Cancelled"
    else
      subscription_status&.titleize || "Unknown"
    end
  end

  def status_badge_class
    case subscription_status&.downcase
    when "active"
      "inline-block px-3 py-1 text-xs font-medium bg-green-100 text-green-700 rounded-full"
    when "trialing"
      "inline-block px-3 py-1 text-xs font-medium bg-blue-100 text-blue-700 rounded-full"
    when "past_due"
      "inline-block px-3 py-1 text-xs font-medium bg-yellow-100 text-yellow-700 rounded-full"
    when "canceled"
      "inline-block px-3 py-1 text-xs font-medium bg-red-100 text-red-700 rounded-full"
    else
      "inline-block px-3 py-1 text-xs font-medium bg-gray-100 text-gray-700 rounded-full"
    end
  end

  def mrr
    return 0.00 unless stripe_subscription_id

    begin
      stripe_subscription =
        Stripe::Subscription.retrieve(stripe_subscription_id)
      return 0.00 unless stripe_subscription.status == "active"

      subscription_item = stripe_subscription.items.data.first
      return 0.00 unless subscription_item

      price = Stripe::Price.retrieve(subscription_item.price.id)
      amount = price.unit_amount / 100.0
      interval = price.recurring.interval

      case interval
      when "month"
        amount
      when "year"
        amount / 12.0
      when "week"
        amount * 4.33
      else
        amount
      end
    rescue Stripe::StripeError => e
      Rails.logger.error "Stripe error calculating MRR: #{e.message}"
      fallback_mrr
    end
  end

  def fallback_mrr
    return 0.00 unless subscription_status&.downcase.in?(%w[active past_due])
    return 0.00 unless package&.price

    case package.duration&.downcase
    when "month"
      package.price
    when "year"
      package.price / 12.0
    when "week"
      package.price * 4.33
    else
      package.price
    end
  end

  def package_name
    package&.name || "No Package"
  end

  def plan_name
    package_name
  end

  def cleaners_count
    cleaners.count
  end

  def cleaners_limit
    return 3 unless package&.feature_matrix

    case package.feature_matrix["cleaners_limit"]
    when Integer
      package.feature_matrix["cleaners_limit"]
    else
      # Fallback based on package name
      case package.name&.downcase
      when "platinum"
        10
      when "premium"
        5
      when "standard"
        3
      else
        3
      end
    end
  end

  def total_bookings
    days_since_created = (Time.current - created_at).to_i / 1.day
    base_bookings = [ days_since_created * 0.5, 0 ].max
    rand(base_bookings.to_i..(base_bookings * 2).to_i)
  end

  def storage_used
    base_storage = total_bookings * 0.01
    "#{base_storage.round(1)} GB"
  end

  def storage_limit
    return "2 GB" unless package&.feature_matrix

    case package.feature_matrix["storage_limit"]
    when String
      package.feature_matrix["storage_limit"]
    else
      case package.name&.downcase
      when "platinum"
        "10 GB"
      when "premium"
        "5 GB"
      when "standard"
        "2 GB"
      else
        "2 GB"
      end
    end
  end

  def owner_admin
    agency_admins.find_by(role: "owner") || agency_admins.first
  end

  # Subscription timeline methods
  def next_invoice_date
    return nil unless stripe_subscription_id

    begin
      stripe_subscription =
        Stripe::Subscription.retrieve(stripe_subscription_id)
      return nil unless stripe_subscription.status == "active"

      # Debug: Log the subscription object
      Rails.logger.info "Stripe subscription: #{stripe_subscription.inspect}"

      # Use the subscription's current period end as the next invoice date
      current_period_end = stripe_subscription["current_period_end"]
      Rails.logger.info "Current period end: #{current_period_end}"
      return nil unless current_period_end

      Time.at(current_period_end)
    rescue Stripe::StripeError => e
      Rails.logger.error "Stripe error getting next invoice date: #{e.message}"
      # Fallback to calculated date
      fallback_next_invoice_date
    end
  end

  def fallback_next_invoice_date
    return nil unless subscription_status&.downcase.in?(%w[active past_due])
    return nil unless package&.price

    last_payment_date =
      payments
        .where(status: "succeeded")
        .order(paid_at: :desc)
        .first
        &.paid_at || created_at

    case package.duration&.downcase
    when "month"
      last_payment_date + 1.month
    when "year"
      last_payment_date + 1.year
    when "week"
      last_payment_date + 1.week
    else
      last_payment_date + 1.month
    end
  end

  def upcoming_invoice_amount
    return 0.00 unless stripe_subscription_id

    begin
      stripe_subscription =
        Stripe::Subscription.retrieve(stripe_subscription_id)
      return 0.00 unless stripe_subscription.status == "active"

      # Get the subscription item to find the price
      subscription_item = stripe_subscription.items.data.first
      return 0.00 unless subscription_item

      # Get the price details
      price = Stripe::Price.retrieve(subscription_item.price.id)
      unit_amount = price["unit_amount"]
      return 0.00 unless unit_amount

      unit_amount / 100.0 # Convert from cents
    rescue Stripe::StripeError => e
      Rails.logger.error "Stripe error getting upcoming invoice amount: #{e.message}"
      # Fallback to package price
      fallback_upcoming_invoice_amount
    end
  end

  def fallback_upcoming_invoice_amount
    return 0.00 unless subscription_status&.downcase.in?(%w[active past_due])
    return 0.00 unless package&.price

    case package.duration&.downcase
    when "month"
      package.price
    when "year"
      package.price
    when "week"
      package.price
    else
      package.price
    end
  end

  def days_until_next_invoice
    return nil unless next_invoice_date
    (next_invoice_date - Time.current).to_i / 1.day
  end

  def trial_end_date
    return nil unless subscription_status&.downcase == "trialing"
    created_at + 14.days # Default 14-day trial
  end

  def days_left_in_trial
    return nil unless trial_end_date
    remaining = (trial_end_date - Time.current).to_i / 1.day
    [ remaining, 0 ].max
  end

  def subscription_start_date
    payments.where(status: "succeeded").order(paid_at: :asc).first&.paid_at ||
      created_at
  end

  def last_payment_date
    payments.where(status: "succeeded").order(paid_at: :desc).first&.paid_at
  end

  def last_payment_amount
    payments.where(status: "succeeded").order(paid_at: :desc).first&.amount
  end

  def payment_history
    payments.where(status: "succeeded").order(paid_at: :desc).limit(10)
  end

  def total_paid
    payments.where(status: "succeeded").sum(:amount) / 100.0 # Convert from cents
  end

  def upcoming_invoice_status
    return "No upcoming invoice" unless next_invoice_date

    days_until = days_until_next_invoice

    case
    when days_until < 0
      "Overdue"
    when days_until == 0
      "Due today"
    when days_until <= 7
      "Due soon"
    else
      "Scheduled"
    end
  end

  def subscription_period
    return nil unless subscription_start_date

    end_date = next_invoice_date || Time.current
    start_date = subscription_start_date

    case package&.duration&.downcase
    when "month"
      "#{start_date.strftime("%B %Y")} - #{end_date.strftime("%B %Y")}"
    when "year"
      "#{start_date.strftime("%Y")} - #{end_date.strftime("%Y")}"
    when "week"
      "Week of #{start_date.strftime("%B %d")} - #{end_date.strftime("%B %d")}"
    else
      "#{start_date.strftime("%B %d, %Y")} - #{end_date.strftime("%B %d, %Y")}"
    end
  end

  # Usage metrics
  def cleaners_usage_percentage
    return 0 unless cleaners_limit > 0
    (cleaners_count.to_f / cleaners_limit * 100).round(1)
  end

  def storage_usage_percentage
    return 0 unless storage_limit

    used_gb = storage_used.gsub(" GB", "").to_f
    limit_gb = storage_limit.gsub(" GB", "").to_f
    return 0 unless limit_gb > 0

    (used_gb / limit_gb * 100).round(1)
  end
end
