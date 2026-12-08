#!/usr/bin/env bash
# Create the application-owned namespaces used by the backend APIs during
# first database initialization.
set -euo pipefail

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    CREATE SCHEMA IF NOT EXISTS springboot AUTHORIZATION "${POSTGRES_USER}";
    CREATE SCHEMA IF NOT EXISTS quarkus AUTHORIZATION "${POSTGRES_USER}";
    CREATE SCHEMA IF NOT EXISTS micronaut AUTHORIZATION "${POSTGRES_USER}";
    CREATE SCHEMA IF NOT EXISTS django AUTHORIZATION "${POSTGRES_USER}";
    CREATE SCHEMA IF NOT EXISTS fastapi AUTHORIZATION "${POSTGRES_USER}";
    CREATE SCHEMA IF NOT EXISTS aspnet AUTHORIZATION "${POSTGRES_USER}";
EOSQL