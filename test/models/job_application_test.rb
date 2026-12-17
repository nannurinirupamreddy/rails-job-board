require "test_helper"

class JobApplicationTest < ActiveSupport::TestCase
  test "a student can apply to a job only once" do
    JobApplication.create!(student: students(:maya), job: jobs(:rails_intern))
    again = JobApplication.new(student: students(:maya), job: jobs(:rails_intern))
    assert_not again.valid?
    assert_includes again.errors[:job_id], "already applied"
  end

  test "the unique index blocks a duplicate even without validations" do
    JobApplication.create!(student: students(:maya), job: jobs(:rails_intern))
    assert_raises(ActiveRecord::RecordNotUnique) do
      JobApplication.new(student: students(:maya), job: jobs(:rails_intern)).save!(validate: false)
    end
  end

  test "note is capped at 2,000 characters" do
    app = JobApplication.new(student: students(:leo), job: jobs(:rails_intern), note: "x" * 2001)
    assert_not app.valid?
  end
end
