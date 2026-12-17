class ApplicationController < ActionController::API
  class BadRequest < StandardError; end

  rescue_from ActiveRecord::RecordNotFound do
    render json: { error: "not found" }, status: :not_found
  end
  rescue_from BadRequest, ActionController::ParameterMissing do |e|
    render json: { error: e.message }, status: :bad_request
  end

  private

  # Bearer token auth for student actions. Job search is public.
  def require_student!
    token = request.authorization.to_s[/\ABearer (.+)\z/, 1]
    @current_student = token && Student.find_by(api_token: token)
    render json: { error: "unauthorized" }, status: :unauthorized unless @current_student
  end

  attr_reader :current_student

  def page_params(max_per_page: 50)
    page = Integer(params.fetch(:page, 1), exception: false)
    per = Integer(params.fetch(:per_page, 20), exception: false)
    raise BadRequest, "page must be a positive integer" unless page&.positive?
    raise BadRequest, "per_page must be 1-#{max_per_page}" unless per && per.between?(1, max_per_page)
    [page, per]
  end
end
