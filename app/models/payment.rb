class Payment < ApplicationRecord
  belongs_to :agency

  # Validations
  validates :stripe_payment_id, presence: true, uniqueness: true
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :currency, presence: true
  validates :status,
            presence: true,
            inclusion: {
              in: %w[pending succeeded failed canceled]
            }

  # Scopes
  scope :succeeded, -> { where(status: "succeeded") }
  scope :pending, -> { where(status: "pending") }
  scope :failed, -> { where(status: "failed") }
  scope :recent, -> { order(paid_at: :desc) }
  scope :this_month,
        -> do
          where(
            paid_at: Time.current.beginning_of_month..Time.current.end_of_month
          )
        end
  scope :this_year,
        -> do
          where(
            paid_at: Time.current.beginning_of_year..Time.current.end_of_year
          )
        end

  # Instance methods
  def amount_in_dollars
    amount / 100.0
  end

  def formatted_amount
    "#{currency.upcase} #{amount_in_dollars}"
  end

  def status_badge_class
    case status
    when "succeeded"
      "bg-green-100 text-green-800"
    when "pending"
      "bg-yellow-100 text-yellow-800"
    when "failed"
      "bg-red-100 text-red-800"
    when "canceled"
      "bg-gray-100 text-gray-800"
    end
  end

  def invoice_number
    "INV-#{id.to_s.rjust(6, "0")}"
  end

  def payment_method
    # In a real app, this would come from Stripe
    "Credit Card"
  end
end
