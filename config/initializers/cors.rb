# The React UI runs on its own origin in development (Vite on :5173).
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins ENV.fetch("CORS_ORIGINS", "http://localhost:5173").split(",")
    resource "/api/*", headers: :any, methods: %i[get post delete options]
  end
end
