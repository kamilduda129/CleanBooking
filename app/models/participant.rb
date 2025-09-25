class Participant < ApplicationRecord
  belongs_to :conversation
  belongs_to :user, polymorphic: true

  validates :role, presence: true
end
