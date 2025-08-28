# Data-Replication (Airbyte) PostgreSQL Job

A Docker image designed for Airbyte data replication model monitoring and metrics collection. This image creates and maintains monitoring schemas in the Airbyte database to collect metrics from data replication jobs and present them for Grafana dashboards.

## Overview

This repository contains a PostgreSQL-based monitoring solution for Airbyte data replication workflows. The image serves two primary purposes:

1. **Initial Deployment**: Creates additional schemas in the Airbyte database to collect metrics from data replication jobs
2. **Continuous Monitoring**: Runs as a cronjob every 5 minutes to update statistical data for monitoring dashboards

## Architecture

The monitoring system consists of three main schemas:

- **`public_staging`**: Contains materialized views that aggregate raw Airbyte data
- **`public_mart`**: Contains business logic and aggregated metrics
- **`public_core`**: Contains core monitoring tables and views

### Materialized Views

The system maintains the following materialized views in the `public_staging` schema:

- `stg_airbyte__workspace__mtr` - Workspace metrics
- `stg_airbyte__actor_definition__mtr` - Actor definition metrics
- `stg_airbyte__actor__mtr` - Actor metrics
- `stg_airbyte__connection__mtr` - Connection metrics
- `stg_airbyte__jobs__mtr` - Job execution metrics
- `stg_airbyte__attempts__mtr` - Job attempt metrics

## Docker Image

### Base Image
- **Base**: `bitnami/postgresql:17.5.0`
- **User**: Runs as non-root user (UID 70)

### Build

```bash
# Build the image
./build.sh

# Or manually
docker build -t tsb-airbyte-psql-job .
```

### Environment Variables

The container expects the following environment variables:

- `PGUSER` / `DB_USER` - PostgreSQL username
- `PGDATABASE` / `DB_NAME` - Database name (defaults to airbyte)
- `PGPASSWORD` - PostgreSQL password
- `DB_HOST` - Database host (defaults to `data-replication-db-airbyte.data-replication.svc.cluster.local`)
- `DB_PORT` - Database port (defaults to 5432)

## Monitoring Logic

### Refresh Strategy

The monitoring system uses a smart refresh strategy:

1. **Initial Population**: If materialized views are empty, performs full refresh without `CONCURRENTLY`
2. **Concurrent Refresh**: For populated views, uses `REFRESH MATERIALIZED VIEW CONCURRENTLY` when unique indexes are available
3. **Fallback**: If concurrent refresh fails, falls back to regular refresh

### Error Handling

- Validates database connectivity before operations
- Checks for schema existence
- Provides detailed logging for troubleshooting
- Implements graceful fallback mechanisms

### Maintenance Tasks

- **Index Creation**: Automatically creates performance indexes
- **View Refresh**: Maintains data freshness with 5-minute intervals
- **Schema Validation**: Checks schema integrity before operations

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is part of the FastBI platform infrastructure.

## Support and Maintain by Fast.BI

For support and questions, contact: support@fast.bi
