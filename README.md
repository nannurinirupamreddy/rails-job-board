# Job Board: Rails API + React Search

A job board with a Ruby on Rails 8 API on PostgreSQL and a React + TypeScript search page. Students search jobs by keyword, location, type and remote, page through the results, save jobs, and apply. Each student can apply to a job only once.

![Search page](docs/search-ui.png)

## What's in it

| Part | Details |
|---|---|
| **API** | Rails 8.1 (API mode), PostgreSQL 16, Puma |
| **Search** | `GET /api/jobs?q=&location=&job_type=&remote=&page=&per_page=`. The keyword matches title or description, case-insensitively, with `%` and `_` treated as literal characters. Results are newest first, with `id` as a tiebreak so pages never overlap. |
| **Students** | Bearer-token auth (`has_secure_token`). Save and unsave a job (`POST`/`DELETE /api/jobs/:id/save`, idempotent), list saved jobs, apply (`POST /api/jobs/:id/applications`), list applications. |
| **Data rules** | Enforced in two places: validations give clear errors, and the database has its own guards (unique indexes on saved jobs and applications, check constraints on job type and status). A duplicate application gets `409`, even when two requests race. |
| **Errors** | JSON everywhere: `400` with a reason for bad parameters, `401`, `404`, `409`, `422`. |
| **UI** | React 19 + TypeScript (Vite). Filters, paging, and an optimistic save button that rolls back if the request fails. |

## Search indexes and the load test

Keyword search is `ILIKE '%term%'`, which a normal B-tree index can't help with because of the leading wildcard. The search indexes live in their own migration so they can be measured on and off:

- **Trigram GIN indexes** (`pg_trgm`) on `title` and `description`
- an expression index on `lower(location)`
- a composite index on `(posted_at DESC, id DESC)` for the default sort
- a composite index on `(job_type, posted_at DESC)` for filtered searches

**Setup:** 100,000 seeded jobs (`JOBS=100000 bin/rails db:seed`, deterministic). The API ran in production mode on one Puma process with 8 threads. `script/loadtest.py` sent 1,000 searches per run from 8 concurrent clients:

| Share of requests | Kind of search |
|---|---|
| 40% | keyword |
| 30% | keyword + location + type |
| 20% | filters only |
| 10% | plain browsing |

There were 3 runs per setup, with the server restarted between setups. Every request returned 200.

| | p50 | p95 | p99 | Throughput |
|---|---|---|---|---|
| Without search indexes | 348–476 ms | 929–936 ms | 956–966 ms | 16 req/s |
| **With search indexes** | **77–86 ms** | **152–155 ms** | **184–188 ms** | **89–95 req/s** |

**The indexes cut p95 latency about 6x (≈930 ms → ≈155 ms) and raised throughput about 5.8x.**

What still costs time with the indexes on: every search also runs `COUNT(*)` for the page count. A common word like "intern" matches tens of thousands of rows, so the count stays expensive even with a trigram index. The next step would be capping or estimating the count for broad searches.

These are local numbers on a 2-core machine with the client on the same box. They're useful for comparing the two setups, not as production capacity.

## Tests

- **API:** 24 Minitest tests (models plus request tests). They cover:
  - search, filters, `%`/`_` escaping, and the pagination tiebreak
  - bad parameters returning `400`
  - token auth, idempotent save, and saved jobs staying private
  - duplicate applications blocked by both the validation and the unique index
- **UI:** 9 Vitest tests for the query builder and the "posted" labels.
- **Checking the tests:** I broke the code 9 ways. The tests catch 8 of them, including:
  - removing the LIKE escaping
  - removing the id tiebreak
  - an auth bypass
  - a saved-jobs leak between students
  - removing the duplicate-application check
  
  The 9th made save non-idempotent in a way the controller's rescue still handles, so behaviour didn't change.
- **CI:** GitHub Actions runs the Rails suite against a Postgres 16 service, then the UI tests and build.

The UI was also checked end to end in headless Chrome against the real API: search, filters, next page, and save. It ran with no console errors.

## Run it

```bash
bundle install
bin/rails db:create db:migrate db:seed        # 100,000 jobs; prints a demo student token
bin/rails server                              # API on :3000

cd web && npm install && npm run dev          # UI on :5173 (CORS allows it)
```

Paste the demo token into the UI's token box to save jobs.

Reproduce the index comparison:

```bash
RAILS_ENV=production SECRET_KEY_BASE=x RAILS_FORCE_SSL=false RAILS_ASSUME_SSL=false bin/rails server
python3 script/loadtest.py --requests 1000 --concurrency 8
bin/rails db:migrate:down VERSION=20261216000002   # drop search indexes, restart server, rerun
bin/rails db:migrate:up   VERSION=20261216000002
```

```bash
bin/rails test        # API tests
cd web && npm test    # UI tests
```
