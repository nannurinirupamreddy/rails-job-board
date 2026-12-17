# Indexes for the job search endpoint, kept in their own migration so the load
# test can measure search with and without them (db:migrate:down / up VERSION=...).
class AddJobSearchIndexes < ActiveRecord::Migration[8.1]
  def change
    enable_extension "pg_trgm"
    # keyword search is ILIKE '%term%' on title or description: only trigram
    # indexes can serve a leading wildcard
    add_index :jobs, :title, using: :gin, opclass: :gin_trgm_ops, name: "index_jobs_on_title_trgm"
    add_index :jobs, :description, using: :gin, opclass: :gin_trgm_ops, name: "index_jobs_on_description_trgm"
    # location filter is a case-insensitive exact match
    add_index :jobs, "lower(location)", name: "index_jobs_on_lower_location"
    # every search sorts newest first; filtered searches also narrow by type
    add_index :jobs, [:posted_at, :id], order: { posted_at: :desc, id: :desc }, name: "index_jobs_on_posted_at_id"
    add_index :jobs, [:job_type, :posted_at], order: { posted_at: :desc }, name: "index_jobs_on_job_type_posted_at"
  end
end
