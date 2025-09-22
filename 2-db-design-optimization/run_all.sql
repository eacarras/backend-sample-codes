-- Run all with psql:
-- psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f run_all.sql
\i schema/001_base.sql
\i seeds/seed_small.sql
\i queries/realistic_workloads.sql
