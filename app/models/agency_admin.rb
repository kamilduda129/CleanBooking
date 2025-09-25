class AgencyAdmin < ApplicationRecord
  belongs_to :agency
  acts_as_tenant(:agency)

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  belongs_to :agency
end
