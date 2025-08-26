-- Script to create unique indexes for materialized views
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
  pk_column text;
BEGIN
  FOREACH view_name IN ARRAY view_names
  LOOP
    -- Check if view already has unique index
    SELECT EXISTS (
      SELECT 1 
      FROM pg_indexes 
      WHERE schemaname || '.' || tablename = view_name 
        AND indexdef LIKE '%UNIQUE%'
    ) INTO has_unique_index;
    
    IF NOT has_unique_index THEN
      -- Try to find primary key or ID column
      SELECT column_name INTO pk_column
      FROM information_schema.columns
      WHERE table_schema || '.' || table_name = view_name
        AND column_name IN ('id', 'actor_id', 'job_id', 'attempt_id', 'connection_id', 'workspace_id', 'definition_id')
      LIMIT 1;
      
      IF pk_column IS NOT NULL THEN
        RAISE NOTICE 'Creating unique index on %.%', view_name, pk_column;
        EXECUTE format('CREATE UNIQUE INDEX IF NOT EXISTS %s_unique_idx ON %s (%s)', 
                      replace(view_name, '.', '_'), 
                      view_name, 
                      pk_column);
      ELSE
        RAISE WARNING 'No suitable primary key column found for %', view_name;
      END IF;
    ELSE
      RAISE NOTICE 'View % already has unique index', view_name;
    END IF;
  END LOOP;
END $$;