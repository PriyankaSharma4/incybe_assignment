# Design notes

```
React (Vite + MUI) ──/api/v1──> Rails API ──> PostgreSQL
                                 ├─ EmployeesController (CRUD, search, pagination)
                                 ├─ MetaController      (form/filter reference data)
                                 └─ InsightsController  ──> Insights::* service objects (SQL aggregates)
```

| Decision | Why |
|---|---|
| Money as `salary_cents` bigint | No float rounding; API exposes major units via `salary` accessors |
| Currency derived from country | Prevents inconsistent records |
| Aggregates (`MIN/MAX/AVG/PERCENTILE_CONT`, window functions) in SQL | One pass in the DB; nothing loaded into Ruby; scales far past 10k |
| Composite index `(country, status, job_title)` | Covers all insight filters/groupings |
| Server-side pagination and search, `per_page` capped at 100 | Never ship 10k rows to the browser |
| Service objects for insights | Unit-testable without HTTP |
| Single Docker image serves API + built UI | One deploy, no CORS |
| PostgreSQL over SQLite | Real percentile functions, realistic deploy |

**Known trade-offs:** `ILIKE '%term%'` search does a sequential scan (fine at 10k rows; add a `pg_trgm`
GIN index beyond ~1M). Hard delete is offered, but the UI nudges towards "terminated".
