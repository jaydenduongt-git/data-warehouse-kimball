---
name: dbt-engineering
description: Build, configure, test, and troubleshoot dbt-core projects, schema routing macros, incremental strategies, sources freshness, and dbt CI gates. Use for dbt models, profiles, packages, and dbt tests.
---

# dbt Engineering

Use this skill when authoring or reviewing `dbt-core` models, macros, sources, snapshots, seeds, and dbt CI pipelines.

## Workflow

1. **Inspect project configuration first:** Read `dbt_project.yml`, `profiles.yml.example`, `packages.yml`, and `macros/generate_schema_name.sql` before adding models or changing target schemas.
2. **Enforce layer & schema boundaries:**
   - Keep raw source declarations and freshness checks in `_sources.yml` inside `staging/`.
   - Route `staging` (`stg`), `intermediate` (`int`), `quarantine`, `marts` (`analytics` or project target), and `semantic` (`sem`) explicitly via `generate_schema_name`.
   - Keep `profiles.yml` secrets in `env_var(...)`; never hardcode credentials.
3. **Design safe materializations & incremental models:**
   - Choose `view`, `table`, `ephemeral`, or `incremental` (`merge` / `delete+insert` with explicit `unique_key`) based on grain, adapter (`dbt-postgres` or `dbt-sqlserver` / ODBC 18), and volume.
   - Quote mixed-case identifiers consistently (`"..."` in PostgreSQL, `[...]` or quoted in T-SQL) so `camelCase` columns do not silently fold or break cross-engine parity.
4. **Verify before done:**
   - Run `dbt parse`, `dbt compile`, and `dbt test` (or `make dbt-parse` / CI) after the final edit and cite exact observed output. Check for false passes (vacuous tests on empty models/fixtures or skipped schema assertions). If `dbt` or the target database is unavailable, report the gap explicitly instead of claiming a pass.

## Hard Boundaries

- Never reference unverified source columns without marking them `VERIFY AGAINST LIVE SCHEMA/SOURCE`.
- Never run `dbt run` or `dbt test` against `staging` or `prod` without explicit authorization.
