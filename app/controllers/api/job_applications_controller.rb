module Api
  class JobApplicationsController < ApplicationController
    before_action :require_student!

    # GET /api/applications
    def index
      apps = current_student.job_applications.includes(job: :employer).order(created_at: :desc)
      render json: { applications: apps.map { |a| { id: a.id, status: a.status, job: a.job.as_card } } }
    end

    # POST /api/jobs/:job_id/applications
    def create
      job = Job.find(params[:job_id])
      app = current_student.job_applications.new(job: job, note: params[:note])
      if app.save
        render json: { id: app.id, job_id: job.id, status: app.status }, status: :created
      elsif app.errors.of_kind?(:job_id, :taken)
        render json: { error: "already applied" }, status: :conflict
      else
        render json: { errors: app.errors.full_messages }, status: :unprocessable_content
      end
    rescue ActiveRecord::RecordNotUnique
      # two requests raced past the validation; the unique index caught it
      render json: { error: "already applied" }, status: :conflict
    end
  end
end
