# Salary Manager

Minimal salary management tool for an HR manager of a 10,000-person organisation.
Rails 7.1+ API (PostgreSQL) + React (Vite, MUI).

## Quick start with Docker (no Ruby, Rails or Postgres needed)

```bash
docker compose up --build        # UI + API on http://localhost:3000, 10k employees seeded on first boot
docker compose --profile test run --rm api-test   # RSpec
docker compose --profile test run --rm ui-test    # Vitest
docker compose down -v           # stop and delete the database
```

## Quick start without Docker

```bash
./setup.sh                          # skeleton, gems, DBs, migrations, 10k seed, npm install
(cd backend && bin/rails s)         # API on :3000
(cd frontend && npm run dev)        # UI on :5173 (proxies /api to :3000)
```

Tests: `cd backend && bundle exec rspec` · `cd frontend && npm test`

> `./setup.sh` runs `rails new` and merges the generated skeleton *around* the committed app code
> (`cp -n`, so nothing committed is overwritten). Commit the generated files too.
> Replace `backend/db/seeds/first_names.txt` and `last_names.txt` with the files supplied with the assignment.

## Seeding

```bash
bin/rails db:seed                      # skips if data exists
FORCE=1 COUNT=10000 bin/rails db:seed  # truncate + reseed
bin/rails seed:benchmark               # naive create! vs bulk insert_all (dev only)
```

## API

| Method | Path | Notes |
|---|---|---|
| GET | `/api/v1/employees` | `q`, `country`, `job_title`, `status`, `page`, `per_page` (max 100) |
| POST / PATCH / DELETE | `/api/v1/employees[/:id]` | body `{ "employee": { full_name, job_title, country, salary, ... } }` |
| GET | `/api/v1/meta` | countries, statuses, employment types, job titles |
| GET | `/api/v1/insights/country?country=US` | stats (min/max/avg/median/quartiles), per-title stats, outliers |
| GET | `/api/v1/insights/overview` | headcount + average/median per country |

## Deploy (Render)

1. `cd frontend && npm install` and commit `package-lock.json`; commit `backend/Gemfile.lock` (from setup).
2. Push to GitHub, then in Render choose **New → Blueprint** and select the repo (`render.yaml`).
3. The container runs `db:prepare` and `db:seed` on boot, so the 10k employees appear automatically.

## Docs

`docs/PRODUCT.md` · `docs/DESIGN.md` · `docs/PERFORMANCE.md` · `docs/AI_USAGE.md`
# incybe_assignment
