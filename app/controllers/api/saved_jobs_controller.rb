module Api
  class SavedJobsController < ApplicationController
    before_action :require_student!

    # GET /api/saved_jobs
    def index
      page, per = page_params
      scope = current_student.saved_jobs
      jobs = Job.where(id: scope.select(:job_id)).newest_first.includes(:employer).offset((page - 1) * per).limit(per)
      render json: { jobs: jobs.map(&:as_card), page: page, per_page: per, total: scope.count }
    end

    # POST /api/jobs/:job_id/save  (idempotent: saving twice returns 200, not an error)
    def create
      job = Job.find(params[:job_id])
      created = false
      begin
        current_student.saved_jobs.find_or_create_by!(job: job) { created = true }
      rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
        created = false # a parallel request saved it first: same end state
      end
      render json: { job_id: job.id, saved: true }, status: created ? :created : :ok
    end

    # DELETE /api/jobs/:job_id/save
    def destroy
      current_student.saved_jobs.where(job_id: params[:job_id]).delete_all
      head :no_content
    end
  end
end
