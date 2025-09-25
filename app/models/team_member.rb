class TeamMember < ApplicationRecord
  belongs_to :team
  belongs_to :cleaner

  validates :team_id, presence: true
  validates :cleaner_id, presence: true
  validates :cleaner_id, uniqueness: { scope: :team_id, message: "is already a member of this team" }
end
