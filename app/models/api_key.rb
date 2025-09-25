class ApiKey < ApplicationRecord
  belongs_to :agency

  validates :name, presence: true
  validates :key_type, presence: true, inclusion: { in: %w[production test webhook] }
  validates :key_value, presence: true, uniqueness: true

  before_validation :generate_key_value, on: :create
  before_validation :set_key_prefix

  scope :active, -> { where(revoked_at: nil) }
  scope :by_type, ->(type) { where(key_type: type) }

  def revoked?
    revoked_at.present?
  end

  def active?
    !revoked?
  end

  def revoke!
    update!(revoked_at: Time.current)
  end

  def masked_key
    return "Key has been revoked" if revoked?
    "#{key_prefix}#{key_value.last(8)}"
  end

  def full_key
    return nil if revoked?
    "#{key_prefix}#{key_value}"
  end

  def display_name
    name.presence || "#{key_type.titleize} API Key"
  end

  def status_badge_class
    case key_type
    when "production"
      "bg-green-100 text-green-800"
    when "test"
      "bg-yellow-100 text-yellow-800"
    when "webhook"
      "bg-purple-100 text-purple-800"
    else
      "bg-gray-100 text-gray-800"
    end
  end

  def status_text
    case key_type
    when "production"
      "Live"
    when "test"
      "Test"
    when "webhook"
      "Webhook"
    else
      "Unknown"
    end
  end

  private

  def generate_key_value
    return if key_value.present?
    self.key_value = SecureRandom.hex(32)
  end

  def set_key_prefix
    case key_type
    when "production"
      self.key_prefix = "pk_live_"
    when "test"
      self.key_prefix = "pk_test_"
    when "webhook"
      self.key_prefix = "whsec_"
    end
  end
end
