#!/bin/bash

# Default values if environment variables are not set
: ${DB_HOST:="data-replication-db-airbyte.data-replication.svc.cluster.local"}
: ${DB_PORT:="5432"}
: ${DB_USER:="$PGUSER"}
: ${DB_NAME:="$PGDATABASE"}

# Log connection information for debugging
echo "Database connection parameters:"
echo "  Host: $DB_HOST"
echo "  Port: $DB_PORT"
echo "  User: $DB_USER"
echo "  Database: $DB_NAME"

# Validate required parameters
if [ -z "$DB_USER" ] || [ -z "$DB_NAME" ]; then
    echo "Error: Database user and name must be provided via environment variables"
    echo "Make sure PGUSER and PGDATABASE or DB_USER and DB_NAME are set"
    exit 1
fi

ROOT_SCRIPT_DIRECTORY="/fastbi/monitoring_schema"

# Check if the schema exists
echo "Checking if schema exists..."
schema_exists=$(PGPASSWORD=$PGPASSWORD psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -t -A -f $ROOT_SCRIPT_DIRECTORY/check_schema.sql)

# Log the result for debugging
echo "Schema check result: $schema_exists"

# If the schema exists, schema_exists will be 1
if [[ $schema_exists -eq 1 ]]; then
    echo "Schema found, checking materialized view status..."
    
    # Check if materialized views are populated
    populated_count=$(PGPASSWORD=$PGPASSWORD psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -t -A -c "
        SELECT COUNT(*) 
        FROM pg_matviews 
        WHERE schemaname = 'public_staging' 
        AND ispopulated = true;
    " 2>/dev/null || echo "0")
    
    total_count=$(PGPASSWORD=$PGPASSWORD psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -t -A -c "
        SELECT COUNT(*) 
        FROM pg_matviews 
        WHERE schemaname = 'public_staging';
    " 2>/dev/null || echo "0")
    
    echo "Found $total_count materialized views, $populated_count are populated"
    
    if [[ $total_count -eq 0 ]]; then
        echo "No materialized views found in public_staging schema"
        exit 0
    fi
    
    if [[ $populated_count -eq 0 ]] || [[ $populated_count -lt $total_count ]]; then
        echo "Running initial population (some/all views are empty)..."
        
        # Initial population without CONCURRENTLY (inline SQL)
        result=$(PGPASSWORD=$PGPASSWORD psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -v ON_ERROR_STOP=1 -c "
            -- Initial population of materialized views in dependency order
            DO \$\$
            DECLARE
                mv_name TEXT;
                mv_list TEXT[] := ARRAY[
                    'stg_airbyte__workspace__mtr',
                    'stg_airbyte__actor_definition__mtr',
                    'stg_airbyte__actor__mtr',
                    'stg_airbyte__connection__mtr',
                    'stg_airbyte__jobs__mtr',
                    'stg_airbyte__attempts__mtr'
                ];
                mv_exists BOOLEAN;
            BEGIN
                FOREACH mv_name IN ARRAY mv_list
                LOOP
                    -- Check if materialized view exists
                    SELECT EXISTS (
                        SELECT 1 FROM pg_matviews 
                        WHERE schemaname = 'public_staging' 
                        AND matviewname = mv_name
                    ) INTO mv_exists;
                    
                    IF mv_exists THEN
                        RAISE NOTICE 'Populating public_staging.%', mv_name;
                        EXECUTE 'REFRESH MATERIALIZED VIEW public_staging.' || mv_name;
                    ELSE
                        RAISE NOTICE 'Skipping %, does not exist', mv_name;
                    END IF;
                END LOOP;
                
                RAISE NOTICE 'Initial population completed successfully';
            END;
            \$\$;
        " 2>&1)
        exit_status=$?
        
        echo "$result"
        
        if [ $exit_status -eq 0 ]; then
            echo "Initial population completed successfully"
        else
            echo "Error during initial population (exit code: $exit_status)"
            exit 1
        fi
        
    else
        echo "All materialized views are populated, running concurrent refresh..."
        
        # Concurrent refresh (inline SQL). Tune session for faster MV refresh (monitoring only).
        result=$(PGPASSWORD=$PGPASSWORD psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -v ON_ERROR_STOP=1 -c "
            SET work_mem = '256MB';
            SET max_parallel_workers_per_gather = 4;
            -- Concurrent refresh of materialized views (no exclusive lock; readers not blocked)
            DO \$\$
            DECLARE
                mv_name TEXT;
                mv_list TEXT[] := ARRAY[
                    'stg_airbyte__workspace__mtr',
                    'stg_airbyte__actor_definition__mtr',
                    'stg_airbyte__actor__mtr',
                    'stg_airbyte__connection__mtr',
                    'stg_airbyte__jobs__mtr',
                    'stg_airbyte__attempts__mtr'
                ];
                mv_exists BOOLEAN;
                has_unique_index BOOLEAN;
            BEGIN
                FOREACH mv_name IN ARRAY mv_list
                LOOP
                    -- Check if materialized view exists
                    SELECT EXISTS (
                        SELECT 1 FROM pg_matviews 
                        WHERE schemaname = 'public_staging' 
                        AND matviewname = mv_name
                    ) INTO mv_exists;
                    
                    IF mv_exists THEN
                        -- Check if it has unique indexes (required for CONCURRENTLY)
                        SELECT EXISTS (
                            SELECT 1 FROM pg_indexes i
                            JOIN pg_class c ON c.relname = i.tablename
                            JOIN pg_namespace n ON n.oid = c.relnamespace
                            WHERE n.nspname = 'public_staging'
                            AND i.tablename = mv_name
                            AND i.indexdef LIKE '%UNIQUE%'
                        ) INTO has_unique_index;
                        
                        IF has_unique_index THEN
                            RAISE NOTICE 'Refreshing public_staging.% concurrently', mv_name;
                            EXECUTE 'REFRESH MATERIALIZED VIEW CONCURRENTLY public_staging.' || mv_name;
                        ELSE
                            RAISE NOTICE 'Refreshing public_staging.% (no unique index, cannot use CONCURRENTLY)', mv_name;
                            EXECUTE 'REFRESH MATERIALIZED VIEW public_staging.' || mv_name;
                        END IF;
                    ELSE
                        RAISE NOTICE 'Skipping %, does not exist', mv_name;
                    END IF;
                END LOOP;
                
                RAISE NOTICE 'Refresh completed successfully';
            END;
            \$\$;
        " 2>&1)
        exit_status=$?
        
        echo "$result"
        
        if [ $exit_status -eq 0 ]; then
            echo "Materialized views refreshed successfully"
        else
            echo "Error refreshing materialized views (exit code: $exit_status)"
            
            # Fallback: try without CONCURRENTLY
            echo "Attempting fallback refresh without CONCURRENTLY..."
            fallback_result=$(PGPASSWORD=$PGPASSWORD psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -v ON_ERROR_STOP=1 -c "
                SET work_mem = '256MB';
                SET max_parallel_workers_per_gather = 4;
                -- Fallback refresh without CONCURRENTLY
                DO \$\$
                DECLARE
                    mv_name TEXT;
                    mv_list TEXT[] := ARRAY[
                        'stg_airbyte__workspace__mtr',
                        'stg_airbyte__actor_definition__mtr',
                        'stg_airbyte__actor__mtr',
                        'stg_airbyte__connection__mtr',
                        'stg_airbyte__jobs__mtr',
                        'stg_airbyte__attempts__mtr'
                    ];
                    mv_exists BOOLEAN;
                BEGIN
                    FOREACH mv_name IN ARRAY mv_list
                    LOOP
                        SELECT EXISTS (
                            SELECT 1 FROM pg_matviews 
                            WHERE schemaname = 'public_staging' 
                            AND matviewname = mv_name
                        ) INTO mv_exists;
                        
                        IF mv_exists THEN
                            RAISE NOTICE 'Fallback refresh of public_staging.%', mv_name;
                            EXECUTE 'REFRESH MATERIALIZED VIEW public_staging.' || mv_name;
                        END IF;
                    END LOOP;
                    
                    RAISE NOTICE 'Fallback refresh completed';
                END;
                \$\$;
            " 2>&1)
            
            fallback_exit_status=$?
            echo "$fallback_result"
            
            if [ $fallback_exit_status -eq 0 ]; then
                echo "Fallback refresh completed successfully"
            else
                echo "Fallback refresh also failed (exit code: $fallback_exit_status)"
                exit 1
            fi
        fi
    fi
    
    # Show final status (optional, can be commented out for cronjob)
    echo "Final status:"
    PGPASSWORD=$PGPASSWORD psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -c "
        SELECT 
            matviewname,
            ispopulated,
            hasindexes
        FROM pg_matviews 
        WHERE schemaname = 'public_staging'
        ORDER BY matviewname;
    " 2>/dev/null || echo "Could not retrieve final status"
    
else
    echo "Schema public_staging does not exist. Materialized views will be refreshed when it is available."
fi