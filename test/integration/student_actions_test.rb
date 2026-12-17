require "test_helper"

class StudentActionsTest < ActionDispatch::IntegrationTest
  def auth(student = :maya)
    { "Authorization" => "Bearer #{students(student).api_token}" }
  end

  test "student actions need a valid token" do
    post "/api/jobs/#{jobs(:rails_intern).id}/save"
    assert_response :unauthorized
    get "/api/saved_jobs", headers: { "Authorization" => "Bearer wrong" }
    assert_response :unauthorized
  end

  test "save is idempotent and unsave removes it" do
    job = jobs(:rails_intern)
    post "/api/jobs/#{job.id}/save", headers: auth
    assert_response :created
    post "/api/jobs/#{job.id}/save", headers: auth
    assert_response :ok
    assert_equal 1, students(:maya).saved_jobs.count

    get "/api/saved_jobs", headers: auth
    assert_equal [job.id], response.parsed_body["jobs"].map { |j| j["id"] }

    delete "/api/jobs/#{job.id}/save", headers: auth
    assert_response :no_content
    assert_equal 0, students(:maya).saved_jobs.count
  end

  test "saved jobs are private to each student" do
    post "/api/jobs/#{jobs(:rails_intern).id}/save", headers: auth(:maya)
    get "/api/saved_jobs", headers: auth(:leo)
    assert_empty response.parsed_body["jobs"]
  end

  test "applying twice returns 409 and keeps one application" do
    job = jobs(:data_analyst)
    post "/api/jobs/#{job.id}/applications", params: { note: "Excited about SQL" }, headers: auth
    assert_response :created
    post "/api/jobs/#{job.id}/applications", headers: auth
    assert_response :conflict
    assert_equal 1, JobApplication.where(student: students(:maya), job: job).count

    get "/api/applications", headers: auth
    assert_equal [job.id], response.parsed_body["applications"].map { |a| a.dig("job", "id") }
  end

  test "an over-long note is rejected with 422" do
    post "/api/jobs/#{jobs(:data_analyst).id}/applications", params: { note: "x" * 2001 }, headers: auth
    assert_response :unprocessable_content
  end

  test "applying to a missing job is 404" do
    post "/api/jobs/999999999/applications", headers: auth
    assert_response :not_found
  end
end
