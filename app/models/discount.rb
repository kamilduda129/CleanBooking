class Discount < ApplicationRecord
  belongs_to :agency

  validates :code, presence: true, uniqueness: { scope: :agency_id }
  validates :discount_type, presence: true, inclusion: { in: %w[percentage fixed] }
  validates :discount_value, presence: true, numericality: {  greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }, if: :percentage?
  validates :discount_value, presence: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 50000 }, if: :fixed_dollar_value?
  validates :minimum_purchase_amount, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 50000 }, allow_nil: true
  validates :total_usage_limit, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 50000 }, allow_nil: true
  validates :usage_limit_per_customer, presence: true, numericality: { greater_than: 0 }
  validate :dates_not_in_past
validate :end_on_or_after_start

private



  before_validation :upcase_code
  before_validation :set_defaults

  enum :discount_type, { percentage: "percentage", fixed_dollar_value: "fixed" }
  enum :status, { active: "active", expired: "expired", scheduled: "scheduled", inactive: "inactive" }

  scope :active, -> { where(status: "active") }
  scope :expired, -> { where(status: "expired") }
  scope :scheduled, -> { where(status: "scheduled") }

  def display_value
    if percentage?
      "#{discount_value}% off"
    else
      "$#{discount_value} off"
    end
  end

  def is_expired?
    expires_at.present? && expires_at < Time.current
  end

  def is_scheduled?
    starts_at.present? && starts_at > Time.current
  end

  def dates_not_in_past
  return if starts_at.blank? && expires_at.blank?

  today = Date.current
  if starts_at.present? && starts_at < today
    errors.add(:starts_at, "can't be in the past")
  end
  if expires_at.present? && expires_at < today
    errors.add(:expires_at, "can't be in the past")
  end
end

def end_on_or_after_start
  return if starts_at.blank? || expires_at.blank?

  if expires_at < starts_at
    errors.add(:expires_at, "must be on or after the start date")
  end
end


  def can_be_used_by?(customer)
    return false unless active?
    return false if is_expired?
    return false if is_scheduled?
    return false if first_time_customers_only && customer.bookings.exists?

    # Check total usage limit
    if total_usage_limit.present?
      return false if usage_count >= total_usage_limit
    end

    # Check per customer usage limit
    customer_usage_count = customer.discount_usages.where(discount: self).count
    return false if customer_usage_count >= usage_limit_per_customer

    true
  end

  def usage_percentage
    return 0 if total_usage_limit.blank?
    ((usage_count.to_f / total_usage_limit) * 100).round(1)
  end

  private

  def upcase_code
    self.code = code&.upcase
  end

  def set_defaults
    self.usage_limit_per_customer ||= 1
    self.usage_count ||= 0
    self.status ||= "active"
  end
end
