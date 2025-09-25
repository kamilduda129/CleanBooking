class Message < ApplicationRecord
  belongs_to :conversation
  belongs_to :sender, polymorphic: true

  validates :content, presence: true, length: { maximum: 1000 }
  validate :not_duplicate_recent_message, on: :create

  # Rate limiting: max 5 messages per 10 seconds per sender per conversation
  def self.rate_limited?(conversation_id:, sender_type:, sender_id:)
    where(conversation_id: conversation_id, sender_type: sender_type, sender_id: sender_id)
      .where("created_at > ?", 10.seconds.ago)
      .count >= 5
  end

  private

  # Prevent duplicate messages (same content, sender, and conversation in last 30 seconds)
  def not_duplicate_recent_message
    if Message.where(conversation_id: conversation_id, sender_type: sender_type, sender_id: sender_id, content: content)
              .where("created_at > ?", 30.seconds.ago).exists?
      errors.add(:base, "Duplicate message detected. Please modify your message.")
    end
  end
end
