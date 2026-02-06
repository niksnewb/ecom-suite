-- Runs only when pg_data volume is empty (first initialization).

-- Create second DB for core services
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'ecom_core') THEN
    CREATE DATABASE ecom_core;
  END IF;
END $$;

-- Create app users (recommended: separate users per DB)
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'saleor') THEN
    CREATE ROLE saleor LOGIN PASSWORD 'Niki1234';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ecom') THEN
    CREATE ROLE ecom LOGIN PASSWORD 'Niki1234';
  END IF;
END $$;

-- Minimal DB-level grants
GRANT ALL PRIVILEGES ON DATABASE saleor TO saleor;
GRANT ALL PRIVILEGES ON DATABASE ecom_core TO ecom;
