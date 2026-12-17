require "test_helper"

class StudentTest < ActiveSupport::TestCase
  test "gets an api token and a normalized email" do
    s = Student.create!(name: "Ana", email: "  Ana@Example.EDU ")
    assert_equal "ana@example.edu", s.email
    assert s.api_token.present?
  end

  test "email must be unique ignoring case" do
    dup = Student.new(name: "Maya 2", email: "MAYA@example.edu")
    assert_not dup.valid?
  end

  test "rejects a malformed email" do
    assert_not Student.new(name: "X", email: "not-an-email").valid?
  end
end
