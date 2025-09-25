class PricingParameterValue < ApplicationRecord
  belongs_to :pricing_parameter

  validates :name, presence: true
  validates :description, presence: true

  scope :ordered, -> { order(created_at: :asc) }

  def display_name
    name.presence || "Unnamed Value"
  end
end
