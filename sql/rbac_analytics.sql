-- Least-privilege RBAC for PMK Kimball Data Warehouse (analytics & supporting schemas).
-- Run as a privileged admin once per environment (dev / preProd / prod) after schemas exist.
-- Passwords MUST be rotated via Secret Manager immediately after provisioning.

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dbt_analytics_runner') THEN
        CREATE ROLE dbt_analytics_runner LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'bi_analytics_reader') THEN
        CREATE ROLE bi_analytics_reader LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ai_analytics_reader') THEN
        CREATE ROLE ai_analytics_reader LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
    END IF;
END
$$;

-- Guardrails against runaway locks or BI/AI scans on Cloud SQL
ALTER ROLE dbt_analytics_runner SET lock_timeout = '30s';
ALTER ROLE dbt_analytics_runner SET statement_timeout = '600s';
ALTER ROLE bi_analytics_reader  SET statement_timeout = '120s';
ALTER ROLE ai_analytics_reader  SET statement_timeout = '30s';

-- Target warehouse schemas
CREATE SCHEMA IF NOT EXISTS stg;
CREATE SCHEMA IF NOT EXISTS "int";
CREATE SCHEMA IF NOT EXISTS quarantine;
CREATE SCHEMA IF NOT EXISTS analytics;
CREATE SCHEMA IF NOT EXISTS sem;

-- 1) dbt_analytics_runner: owns transforms in warehouse schemas, read-only on upstream raw tables
GRANT USAGE, CREATE ON SCHEMA stg, "int", quarantine, analytics, sem TO dbt_analytics_runner;
GRANT SELECT, INSERT, UPDATE, DELETE, TRUNCATE ON ALL TABLES IN SCHEMA stg, "int", quarantine, analytics, sem TO dbt_analytics_runner;
ALTER DEFAULT PRIVILEGES IN SCHEMA stg, "int", quarantine, analytics, sem
    GRANT SELECT, INSERT, UPDATE, DELETE, TRUNCATE ON TABLES TO dbt_analytics_runner;

-- Upstream preProd schema: read-only access (explicitly exclude legacy mv* / vwBi* in dbt sources)
GRANT USAGE ON SCHEMA "preProd" TO dbt_analytics_runner;
GRANT SELECT ON ALL TABLES IN SCHEMA "preProd" TO dbt_analytics_runner;

-- 2) bi_analytics_reader: SELECT-only on governed semantic layer (zero access to raw, stg, int, quarantine, or unmasked PII)
REVOKE ALL ON SCHEMA public, "preProd", stg, "int", quarantine, analytics FROM bi_analytics_reader;
GRANT USAGE ON SCHEMA sem TO bi_analytics_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA sem TO bi_analytics_reader;
ALTER DEFAULT PRIVILEGES FOR ROLE dbt_analytics_runner IN SCHEMA sem
    GRANT SELECT ON TABLES TO bi_analytics_reader;

-- 3) ai_analytics_reader: strict read-only on governed semantic layer with 30s timeout
REVOKE ALL ON SCHEMA public, "preProd", stg, "int", quarantine, analytics FROM ai_analytics_reader;
GRANT USAGE ON SCHEMA sem TO ai_analytics_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA sem TO ai_analytics_reader;
ALTER DEFAULT PRIVILEGES FOR ROLE dbt_analytics_runner IN SCHEMA sem
    GRANT SELECT ON TABLES TO ai_analytics_reader;
