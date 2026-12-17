class Student < ApplicationRecord
  has_secure_token :api_token
  has_many :saved_jobs, dependent: :delete_all
  has_many :job_applications, dependent: :delete_all

  validates :name, presence: true, length: { maximum: 100 }
  validates :email, presence: true, uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }

  before_validation { self.email = email.to_s.strip.downcase }
end
