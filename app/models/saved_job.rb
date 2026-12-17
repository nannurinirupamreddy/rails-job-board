class SavedJob < ApplicationRecord
  belongs_to :student
  belongs_to :job

  validates :job_id, uniqueness: { scope: :student_id }
end
