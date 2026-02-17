-- This file contains the refresh commands for the materialized views with fallback.
-- For faster refresh when run directly, set before executing:
--   SET work_mem = '256MB';
--   SET max_parallel_workers_per_gather = 4;
-- Ensure source tables have indexes: run source_table_indexes.sql once (or ./run_source_table_indexes.sh).
DO $$
DECLARE
  view_name text;
  view_names text[] := ARRAY[
    'public_staging.stg_airbyte__actor__mtr',
    'public_staging.stg_airbyte__actor_definition__mtr',
    'public_staging.stg_airbyte__attempts__mtr',
    'public_staging.stg_airbyte__connection__mtr',
    'public_staging.stg_airbyte__jobs__mtr',
    'public_staging.stg_airbyte__workspace__mtr'
  ];
  has_unique_index boolean;
BEGIN
  FOREACH view_name IN ARRAY view_names
  LOOP
    -- Check if the materialized view has a unique index
    SELECT EXISTS (
      SELECT 1 
      FROM pg_indexes 
      WHERE schemaname || '.' || tablename = view_name 
        AND indexdef LIKE '%UNIQUE%'
    ) INTO has_unique_index;
    
    -- Refresh with appropriate method based on index existence
    IF has_unique_index THEN
      RAISE NOTICE 'Refreshing % concurrently (has unique index)', view_name;
      EXECUTE format('REFRESH MATERIALIZED VIEW CONCURRENTLY %s', view_name);
    ELSE
      RAISE NOTICE 'Refreshing % non-concurrently (no unique index)', view_name;
      EXECUTE format('REFRESH MATERIALIZED VIEW %s', view_name);
    END IF;
  END LOOP;
END $$;