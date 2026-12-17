module Api
  class JobsController < ApplicationController
    MAX_QUERY = 100

    # GET /api/jobs?q=&location=&job_type=&remote=&page=&per_page=
    def index
      page, per = page_params
      q = params[:q].to_s
      raise BadRequest, "q is too long" if q.length > MAX_QUERY
      job_type = params[:job_type].presence
      raise BadRequest, "job_type must be one of #{Job::JOB_TYPES.join(', ')}" if job_type && !Job::JOB_TYPES.include?(job_type)
      remote = case params[:remote]
               when nil, "" then nil
               when "true" then true
               when "false" then false
               else raise BadRequest, "remote must be true or false"
               end

      scope = Job.search(q: q, location: params[:location], job_type: job_type, remote: remote)
      total = scope.count
      jobs = scope.newest_first.includes(:employer).offset((page - 1) * per).limit(per)
      render json: {
        jobs: jobs.map(&:as_card),
        page: page, per_page: per, total: total, total_pages: (total.to_f / per).ceil
      }
    end

    # GET /api/jobs/:id
    def show
      job = Job.includes(:employer).find(params[:id])
      render json: job.as_card.merge(description: job.description, industry: job.employer.industry)
    end
  end
end
