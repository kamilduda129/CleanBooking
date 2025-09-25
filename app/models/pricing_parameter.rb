class PricingParameter < ApplicationRecord
  belongs_to :agency
  has_many :pricing_parameter_values, dependent: :destroy

  validates :name, presence: true
  validates :description, presence: true

  accepts_nested_attributes_for :pricing_parameter_values, allow_destroy: true, reject_if: :all_blank

  scope :active, -> { where(archived_at: nil) }
  scope :ordered, -> { order(created_at: :desc) }

  def archived?
    archived_at.present?
  end

  def active?
    !archived?
  end

  def archive!
    update!(archived_at: Time.current)
  end

  def values_count
    pricing_parameter_values.count
  end

  def display_name
    name.presence || "Unnamed Parameter"
  end
end
