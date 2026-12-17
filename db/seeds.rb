# Seeds a realistic-size job board. JOBS controls the size (default 100,000).
#   JOBS=100000 bin/rails db:seed
# Deterministic: the same JOBS value always produces the same rows.
rng = Random.new(42)
n_jobs = Integer(ENV.fetch("JOBS", 100_000))

industries = %w[Software Finance Healthcare Education Retail Energy Media Government Nonprofit Manufacturing]
prefixes = %w[Blue North Summit Bright Harbor Pioneer Atlas Cedar Vertex Lumen Granite Orbit Maple Signal Beacon]
suffixes = %w[Labs Health Capital Systems Group Partners Analytics Works Studios Bank]
cities = ["New York, NY", "San Francisco, CA", "Seattle, WA", "Austin, TX", "Boston, MA", "Chicago, IL",
          "Denver, CO", "Atlanta, GA", "Los Angeles, CA", "Raleigh, NC", "Pittsburgh, PA", "Stony Brook, NY"]
roles = ["Software Engineer", "Data Analyst", "Product Designer", "Marketing Associate", "Financial Analyst",
         "Research Assistant", "Machine Learning Engineer", "Customer Success Associate", "Operations Analyst",
         "Frontend Engineer", "Backend Engineer", "Recruiting Coordinator", "Data Scientist", "UX Researcher",
         "Business Analyst", "Site Reliability Engineer", "Mobile Engineer", "Sales Development Rep"]
levels = ["Intern", "Summer Intern", "New Grad", "Associate", "Part-Time"]
skills = %w[Python SQL React TypeScript Ruby Rails Go Java Excel Tableau Figma Kubernetes AWS Spark Swift Kotlin]
duties = ["build product features", "analyze customer data", "ship APIs used by millions",
          "run experiments", "partner with design and product", "improve reliability",
          "write clear documentation", "talk to customers every week"]

now = Time.current
ActiveRecord::Base.transaction do
  JobApplication.delete_all
  SavedJob.delete_all
  Job.delete_all
  Employer.delete_all

  employer_rows = prefixes.product(suffixes).map do |p, s|
    { name: "#{p} #{s}", industry: industries[rng.rand(industries.size)], created_at: now, updated_at: now }
  end
  employer_ids = Employer.insert_all!(employer_rows, returning: :id).rows.flatten

  n_jobs.times.each_slice(5_000) do |slice|
    rows = slice.map do
      type = %w[internship internship full_time part_time][rng.rand(4)]
      level = type == "internship" ? levels[rng.rand(2)] : levels[2 + rng.rand(3)]
      picked = skills.sample(3, random: rng)
      {
        employer_id: employer_ids[rng.rand(employer_ids.size)],
        title: "#{roles[rng.rand(roles.size)]} #{level}",
        description: "You will #{duties.sample(2, random: rng).join(' and ')}. We use #{picked.join(', ')}.",
        location: cities[rng.rand(cities.size)],
        job_type: type,
        remote: rng.rand < 0.3,
        posted_at: now - rng.rand(180 * 24 * 3600),
        created_at: now, updated_at: now
      }
    end
    Job.insert_all!(rows)
  end
end
puts "Seeded #{Employer.count} employers and #{Job.count} jobs"

demo = Student.find_or_create_by!(email: "demo@example.edu") { |s| s.name = "Demo Student" }
puts "Demo student token (for the UI's token box): #{demo.api_token}"
