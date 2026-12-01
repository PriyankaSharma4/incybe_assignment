# Performance

Seed script (`EmployeeSeeder`):
- Names are read once; rows are built in memory with a seeded `Random` (deterministic).
- `insert_all` in batches of 5,000 inside a single transaction: no per-row validation/callbacks/INSERT.
- Idempotent: `TRUNCATE ... RESTART IDENTITY` inside the same transaction.

Measure on your machine and paste results here:

```
bin/rails seed:benchmark N=1000
FORCE=1 bin/rails db:seed        # prints build and insert timings for 10,000 rows
```

| Approach | 10,000 rows |
|---|---|
| naive `create!` loop | _fill in_ |
| `insert_all` batches (this repo) | _fill in_ |
