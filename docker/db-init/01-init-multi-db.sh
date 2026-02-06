#!/usr/bin/env bash
set -euo pipefail

# This runs ONLY on first init (when pg_data is empty).

# Create the core database
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<SQL
DO \$\$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = '${CORE_DB_NAME}') THEN
    CREATE DATABASE "${CORE_DB_NAME}";
  END IF;
END
\$\$;
SQL

# Create roles + grants
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<SQL
DO \$\$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '${SALEOR_DB_USER}') THEN
    CREATE ROLE "${SALEOR_DB_USER}" LOGIN PASSWORD '${SALEOR_DB_PASSWORD}';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '${CORE_DB_USER}') THEN
    CREATE ROLE "${CORE_DB_USER}" LOGIN PASSWORD '${CORE_DB_PASSWORD}';
  END IF;
END
\$\$;

GRANT ALL PRIVILEGES ON DATABASE "${SALEOR_DB_NAME}" TO "${SALEOR_DB_USER}";
GRANT ALL PRIVILEGES ON DATABASE "${CORE_DB_NAME}" TO "${CORE_DB_USER}";
SQL
