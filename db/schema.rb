# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_16_000002) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pg_trgm"

  create_table "employers", force: :cascade do |t|
    t.string "name", null: false
    t.string "industry"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_employers_on_name", unique: true
  end

  create_table "job_applications", force: :cascade do |t|
    t.bigint "student_id", null: false
    t.bigint "job_id", null: false
    t.string "status", default: "submitted", null: false
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["job_id"], name: "index_job_applications_on_job_id"
    t.index ["student_id", "job_id"], name: "index_job_applications_on_student_id_and_job_id", unique: true
    t.index ["student_id"], name: "index_job_applications_on_student_id"
    t.check_constraint "status::text = ANY (ARRAY['submitted'::character varying, 'withdrawn'::character varying]::text[])", name: "job_applications_status_valid"
  end

  create_table "jobs", force: :cascade do |t|
    t.bigint "employer_id", null: false
    t.string "title", null: false
    t.text "description", default: "", null: false
    t.string "location", null: false
    t.string "job_type", null: false
    t.boolean "remote", default: false, null: false
    t.datetime "posted_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((location)::text)", name: "index_jobs_on_lower_location"
    t.index ["description"], name: "index_jobs_on_description_trgm", opclass: :gin_trgm_ops, using: :gin
    t.index ["employer_id"], name: "index_jobs_on_employer_id"
    t.index ["job_type", "posted_at"], name: "index_jobs_on_job_type_posted_at", order: { posted_at: :desc }
    t.index ["posted_at", "id"], name: "index_jobs_on_posted_at_id", order: :desc
    t.index ["title"], name: "index_jobs_on_title_trgm", opclass: :gin_trgm_ops, using: :gin
    t.check_constraint "job_type::text = ANY (ARRAY['internship'::character varying, 'full_time'::character varying, 'part_time'::character varying]::text[])", name: "jobs_job_type_valid"
  end

  create_table "saved_jobs", force: :cascade do |t|
    t.bigint "student_id", null: false
    t.bigint "job_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["job_id"], name: "index_saved_jobs_on_job_id"
    t.index ["student_id", "job_id"], name: "index_saved_jobs_on_student_id_and_job_id", unique: true
    t.index ["student_id"], name: "index_saved_jobs_on_student_id"
  end

  create_table "students", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "api_token", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["api_token"], name: "index_students_on_api_token", unique: true
    t.index ["email"], name: "index_students_on_email", unique: true
  end

  add_foreign_key "job_applications", "jobs", on_delete: :cascade
  add_foreign_key "job_applications", "students", on_delete: :cascade
  add_foreign_key "jobs", "employers"
  add_foreign_key "saved_jobs", "jobs", on_delete: :cascade
  add_foreign_key "saved_jobs", "students", on_delete: :cascade
end
