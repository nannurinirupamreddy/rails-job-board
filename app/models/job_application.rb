class JobApplication < ApplicationRecord
  STATUSES = %w[submitted withdrawn].freeze

  belongs_to :student
  belongs_to :job

  validates :status, inclusion: { in: STATUSES }
  validates :note, length: { maximum: 2000 }
  validates :job_id, uniqueness: { scope: :student_id, message: "already applied" }
end
