require "test_helper"

class JobTest < ActiveSupport::TestCase
  test "requires a known job type" do
    job = jobs(:rails_intern).dup
    job.job_type = "gig"
    assert_not job.valid?
    assert_includes job.errors[:job_type], "is not included in the list"
  end

  test "database rejects an unknown job type even if validations are skipped" do
    assert_raises(ActiveRecord::StatementInvalid) do
      jobs(:rails_intern).update_column(:job_type, "gig")
    end
  end

  test "keyword search matches title or description, case-insensitively" do
    assert_equal [jobs(:rails_intern)], Job.search(q: "rails").to_a
    assert_equal [jobs(:data_analyst)], Job.search(q: "PATIENT").to_a
  end

  test "keyword search treats % and _ literally" do
    assert_equal [jobs(:remote_intern)], Job.search(q: "100%").to_a
    assert_empty Job.search(q: "_").to_a
  end

  test "filters combine: location, type and remote" do
    found = Job.search(location: " boston, ma ", job_type: "internship", remote: true).to_a
    assert_equal [jobs(:remote_intern)], found
  end

  test "newest_first breaks posted_at ties by id" do
    tie = Time.utc(2026, 1, 1)
    created = 6.times.map { |i| Job.create!(employer: employers(:atlas), title: "Tie #{i}", location: "Austin, TX", job_type: "internship", posted_at: tie) }
    ids = Job.where(posted_at: tie).newest_first.pluck(:id)
    assert_equal created.map(&:id).sort.reverse, ids
    # the order must not rely on how Postgres happens to break ties
    assert_match(/"jobs"."id" DESC/, Job.newest_first.to_sql)
  end
end
