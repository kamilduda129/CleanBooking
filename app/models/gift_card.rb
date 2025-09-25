class GiftCard < ApplicationRecord
  belongs_to :agency
  has_many :gift_card_transactions, dependent: :destroy

  validates :code, presence: true, uniqueness: { scope: :agency_id }
  validates :amount, presence: true, numericality: { less_than_or_equal_to: 50000, greater_than: 0 }
  validates :balance, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :recipient_name, presence: true
  validates :recipient_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :expires_at, presence: true

  enum :status, { active: 0, redeemed: 1, expired: 2 }

  before_validation :generate_code, :set_defaults
  before_save :update_status

  scope :active, -> { where(status: :active) }
  scope :redeemed, -> { where(status: :redeemed) }
  scope :expired, -> { where(status: :expired) }
  scope :by_status, ->(status) { where(status: status) if status.present? }

  def display_code
    "#{code} (#{gift_card_id})"
  end

  def gift_card_id
    "gc_#{id.to_s.rjust(10, '0')}"
  end

  def is_expired?
    expires_at < Time.current
  end

  def is_redeemed?
    balance == 0
  end

  def can_be_redeemed?
    active? && balance > 0 && !is_expired?
  end

  def redeem_amount(amount_to_redeem)
    return false unless can_be_redeemed?
    return false if amount_to_redeem > balance

    self.balance -= amount_to_redeem
    self.status = :redeemed if balance == 0
    save
  end

  def status_badge_class
    case status
    when "active"
      "bg-green-100 text-green-800"
    when "redeemed"
      "bg-purple-100 text-purple-800"
    when "expired"
      "bg-orange-100 text-orange-800"
    else
      "bg-gray-100 text-gray-800"
    end
  end

  def status_text
    status.humanize
  end

  def days_until_expiry
    return 0 if is_expired?
    ((expires_at - Time.current) / 1.day).to_i
  end

  def format_amount
    "$#{amount.to_f}"
  end

  def format_balance
    "$#{balance.to_f}"
  end

  private

  def generate_code
    return if code.present?

    loop do
      self.code = "CLEAN-#{Time.current.year}-#{SecureRandom.alphanumeric(4).upcase}"
      break unless GiftCard.exists?(code: code, agency_id: agency_id)
    end
  end

  def set_defaults
    self.balance ||= amount
    self.status ||= :active
  end

  def update_status
    if is_expired? && active?
      self.status = :expired
    elsif is_redeemed? && active?
      self.status = :redeemed
    end
  end
end
