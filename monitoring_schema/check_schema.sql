-- This file will check if the 'public_staging' schema exists and return a count of 1 if it does
SELECT 1 FROM information_schema.schemata WHERE schema_name = 'public_staging';