class Service < ApplicationRecord
  include HasObfuscatedId

  belongs_to :agency
  scope :active, -> { where(archived_at: nil) }
end
