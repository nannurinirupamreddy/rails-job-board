Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    resources :jobs, only: [:index, :show] do
      resource :save, only: [:create, :destroy], controller: "saved_jobs"
      resources :applications, only: [:create], controller: "job_applications"
    end
    resources :saved_jobs, only: [:index]
    resources :applications, only: [:index], controller: "job_applications"
  end
end
