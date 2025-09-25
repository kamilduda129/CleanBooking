class Team < ApplicationRecord
  belongs_to :agency
  has_many :team_members, dependent: :destroy
  has_many :cleaners, through: :team_members

  validates :name, presence: true, length: { maximum: 100 }
  validates :agency_id, presence: true
  validates :name, uniqueness: { scope: :agency_id, message: "Team name already exists. Please choose a different name." }

  scope :ordered, -> { order(created_at: :desc) }

  def member_count
    cleaners.count
  end

  def display_name
    name.presence || "Unnamed Team"
  end
end
