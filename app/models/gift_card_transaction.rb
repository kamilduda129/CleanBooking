class GiftCardTransaction < ApplicationRecord
  belongs_to :gift_card

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :transaction_type, presence: true

  enum :transaction_type, { redemption: 0, refund: 1 }

  scope :redemptions, -> { where(transaction_type: :redemption) }
  scope :refunds, -> { where(transaction_type: :refund) }

  def format_amount
    "$#{amount.to_f}"
  end

  def transaction_type_text
    transaction_type.humanize
  end
end
