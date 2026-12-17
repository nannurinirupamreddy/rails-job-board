class CreateCoreTables < ActiveRecord::Migration[8.1]
  def change
    create_table :employers do |t|
      t.string :name, null: false
      t.string :industry
      t.timestamps
    end
    add_index :employers, :name, unique: true

    create_table :jobs do |t|
      t.references :employer, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description, null: false, default: ""
      t.string :location, null: false
      t.string :job_type, null: false
      t.boolean :remote, null: false, default: false
      t.datetime :posted_at, null: false
      t.timestamps
    end
    add_check_constraint :jobs, "job_type IN ('internship', 'full_time', 'part_time')", name: "jobs_job_type_valid"

    create_table :students do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :api_token, null: false
      t.timestamps
    end
    add_index :students, :email, unique: true
    add_index :students, :api_token, unique: true

    create_table :saved_jobs do |t|
      t.references :student, null: false, foreign_key: { on_delete: :cascade }
      t.references :job, null: false, foreign_key: { on_delete: :cascade }
      t.timestamps
    end
    add_index :saved_jobs, [:student_id, :job_id], unique: true

    create_table :job_applications do |t|
      t.references :student, null: false, foreign_key: { on_delete: :cascade }
      t.references :job, null: false, foreign_key: { on_delete: :cascade }
      t.string :status, null: false, default: "submitted"
      t.text :note
      t.timestamps
    end
    add_index :job_applications, [:student_id, :job_id], unique: true
    add_check_constraint :job_applications, "status IN ('submitted', 'withdrawn')", name: "job_applications_status_valid"
  end
end
