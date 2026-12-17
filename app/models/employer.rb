class Employer < ApplicationRecord
  has_many :jobs, dependent: :destroy

  validates :name, presence: true, uniqueness: true, length: { maximum: 120 }
end
