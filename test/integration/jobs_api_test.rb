require "test_helper"

class JobsApiTest < ActionDispatch::IntegrationTest
  test "lists jobs newest first with pagination metadata" do
    get "/api/jobs", params: { per_page: 2 }
    assert_response :ok
    body = response.parsed_body
    assert_equal [jobs(:rails_intern).id, jobs(:data_analyst).id], body["jobs"].map { |j| j["id"] }
    assert_equal({ "page" => 1, "per_page" => 2, "total" => 4, "total_pages" => 2 },
                 body.slice("page", "per_page", "total", "total_pages"))
  end

  test "page 2 continues where page 1 stopped, with no overlap" do
    first = (get("/api/jobs", params: { per_page: 2 }) && response.parsed_body["jobs"].map { |j| j["id"] })
    second = (get("/api/jobs", params: { per_page: 2, page: 2 }) && response.parsed_body["jobs"].map { |j| j["id"] })
    assert_empty first & second
    assert_equal 4, (first + second).uniq.size
  end

  test "searches by keyword and filters" do
    get "/api/jobs", params: { q: "intern", remote: "true" }
    assert_equal [jobs(:remote_intern).id], response.parsed_body["jobs"].map { |j| j["id"] }
    get "/api/jobs", params: { location: "Seattle, WA", job_type: "part_time" }
    assert_equal [jobs(:old_part_time).id], response.parsed_body["jobs"].map { |j| j["id"] }
  end

  test "job card includes the employer name" do
    get "/api/jobs/#{jobs(:data_analyst).id}"
    assert_response :ok
    assert_equal "Cedar Health", response.parsed_body["employer"]
    assert_equal "Healthcare", response.parsed_body["industry"]
  end

  test "bad parameters get 400 with a reason" do
    [{ page: 0 }, { page: "x" }, { per_page: 51 }, { job_type: "gig" }, { remote: "yes" }, { q: "a" * 101 }].each do |p|
      get "/api/jobs", params: p
      assert_response :bad_request, "expected 400 for #{p}"
      assert response.parsed_body["error"].present?
    end
  end

  test "unknown job is 404 json" do
    get "/api/jobs/999999999"
    assert_response :not_found
    assert_equal "not found", response.parsed_body["error"]
  end
end
