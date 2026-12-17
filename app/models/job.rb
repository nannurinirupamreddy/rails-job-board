class Job < ApplicationRecord
  JOB_TYPES = %w[internship full_time part_time].freeze

  belongs_to :employer
  has_many :saved_jobs, dependent: :delete_all
  has_many :job_applications, dependent: :delete_all

  validates :title, presence: true, length: { maximum: 150 }
  validates :location, presence: true, length: { maximum: 100 }
  validates :job_type, inclusion: { in: JOB_TYPES }
  validates :posted_at, presence: true

  # Newest first, with id as a tiebreak so pages never overlap or skip rows.
  scope :newest_first, -> { order(posted_at: :desc, id: :desc) }

  # Each filter is optional. The keyword matches title or description and is
  # escaped, so a search for "100%" or "c_sharp" means exactly that.
  def self.search(q: nil, location: nil, job_type: nil, remote: nil)
    rel = all
    if q.present?
      pattern = "%#{sanitize_sql_like(q.strip)}%"
      rel = rel.where("jobs.title ILIKE :p OR jobs.description ILIKE :p", p: pattern)
    end
    rel = rel.where("lower(jobs.location) = ?", location.strip.downcase) if location.present?
    rel = rel.where(job_type: job_type) if job_type.present?
    rel = rel.where(remote: remote) unless remote.nil?
    rel
  end

  def as_card
    {
      id: id, title: title, employer: employer.name, location: location,
      job_type: job_type, remote: remote, posted_at: posted_at.iso8601
    }
  end
end
