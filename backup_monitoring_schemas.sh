#!/bin/bash

# PostgreSQL Schema Backup Script - Creates clean plain text SQL files
# Usage: ./backup_schema.sh <password> <schema_name>

# Check if required parameters are provided
if [ $# -ne 2 ]; then
    echo "Usage: $0 <password> <schema_name>"
    echo "Example: $0 mypassword public_staging"
    exit 1
fi

# Parameters
PASSWORD="$1"
SCHEMA_NAME="$2"

# Database connection details
HOST="127.0.0.1"
PORT="5432"
USERNAME="postgres"
DATABASE="airbyte"

# Output file name with timestamp
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
OUTPUT_FILE="${SCHEMA_NAME}_schema_backup_${TIMESTAMP}.sql"

echo "Starting schema backup..."
echo "Host: $HOST:$PORT"
echo "Database: $DATABASE"
echo "Schema: $SCHEMA_NAME"
echo "Output file: $OUTPUT_FILE"
echo "----------------------------------------"

# Set password as environment variable for pg_dump
export PGPASSWORD="$PASSWORD"

# Execute pg_dump to create plain text SQL
TEMP_FILE="${SCHEMA_NAME}_temp_${TIMESTAMP}.sql"

pg_dump -h "$HOST" \
        -p "$PORT" \
        -U "$USERNAME" \
        -d "$DATABASE" \
        --schema-only \
        --schema="$SCHEMA_NAME" \
        --no-owner \
        --no-privileges \
        --no-tablespaces \
        --no-comments \
        -f "$TEMP_FILE"

# Check if backup was successful
if [ $? -ne 0 ]; then
    echo "❌ Schema backup failed!"
    rm -f "$TEMP_FILE"
    exit 1
fi

# Clean the backup file by removing problematic SET statements
echo "Cleaning problematic SET statements..."
grep -v -E '^SET (transaction_timeout|lock_timeout|idle_in_transaction_session_timeout|client_encoding|standard_conforming_strings|check_function_bodies|xmloption|client_min_messages|row_security)' "$TEMP_FILE" > "$OUTPUT_FILE"

# Remove temporary file
rm -f "$TEMP_FILE"

# Clear password from environment
unset PGPASSWORD

# Check if backup was successful
if [ -f "$OUTPUT_FILE" ] && [ -s "$OUTPUT_FILE" ]; then
    echo "----------------------------------------"
    echo "✅ Clean schema backup completed successfully!"
    echo "File: $OUTPUT_FILE"
    echo "Size: $(du -h "$OUTPUT_FILE" | cut -f1)"
    echo ""
    echo "To restore this backup, use:"
    echo "psql -h host -U username -d target_database -f $OUTPUT_FILE"
    echo ""
    echo "This is a clean plain text SQL file without problematic SET statements."
else
    echo "❌ Schema backup failed!"
    exit 1
fi

echo "Done."