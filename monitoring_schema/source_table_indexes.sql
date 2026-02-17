-- Indexes on Airbyte source tables to speed up the month filter used by
-- stg_airbyte__attempts__mtr and stg_airbyte__jobs__mtr.
-- Run once on the same database (e.g. airbyte) where public.attempts and public.jobs live.
-- Requires CREATE on public schema (or ask Airbyte/DB owner to create these).
--
-- IMPORTANT: CREATE INDEX CONCURRENTLY cannot run inside a transaction block.
-- Run each statement separately (e.g. one at a time in your SQL client), or use:
--   ./run_source_table_indexes.sh
-- from this directory (with PGPASSWORD, PGHOST, etc. set as needed).

-- Run this statement alone:
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_attempts_updated_at
  ON public.attempts (updated_at);

-- Then run this statement alone:
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_jobs_updated_at
  ON public.jobs (updated_at);
