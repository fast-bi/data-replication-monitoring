#!/bin/bash
# Run each CREATE INDEX CONCURRENTLY in its own transaction (required by PostgreSQL).
# Set PGHOST, PGPORT, PGUSER, PGDATABASE (or PGDATABASE=airbyte), PGPASSWORD as needed.

set -e

echo "Creating index idx_attempts_updated_at..."
psql -v ON_ERROR_STOP=1 -c "
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_attempts_updated_at
  ON public.attempts (updated_at);
"

echo "Creating index idx_jobs_updated_at..."
psql -v ON_ERROR_STOP=1 -c "
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_jobs_updated_at
  ON public.jobs (updated_at);
"

echo "Done."
