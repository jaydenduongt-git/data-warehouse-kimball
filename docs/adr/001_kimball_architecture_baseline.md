# ADR-001: PMK Kimball Warehouse Baseline Stack & Naming Standard

- **Status:** Accepted
- **Date:** 2026-12-04
- **Owner:** Data Platform Architect / PMK Stakeholders

## Context
PMK needs a governed Kimball star schema consuming `ingestion/pmk_dw_preprod/` without breaking existing BI models, operable by a lean team today and portable to BigQuery later if scale requires it.

## Decision
1. **Baseline Stack:** Python ELT + Google Cloud SQL for PostgreSQL (`pmk_dw`) + `dbt-core` (`stg*` → `int*` → `mart` → `sem*`) + Cloud Run Jobs.
2. **Naming & Time:** Strict English `camelCase` identifiers everywhere in target layers (explicitly quoted in PostgreSQL); `Asia/Ho_Chi_Minh` normalized to `TIMESTAMPTZ` with half-open `[start, end)` intervals; UTF-8 Vietnamese text preserved without stripping diacritics.
3. **SCD & Eligibility:** Historical facts join SCD Type 2 dimensions via point-in-time surrogate keys (`validFrom`/`validTo`), never `isCurrent = true`; reporting eligibility (`reportingStatus`: `included`/`excluded`/`review`) is governed separately from malformed-row quarantine.

## Consequences & Rollback
- **Tradeoff:** Mixed-case `camelCase` requires consistent identifier quoting in PostgreSQL SQL/dbt models, in exchange for cross-engine identifier stability with BigQuery.
- **Revisit Trigger:** Warehouse analytical concurrency or storage exceeds Cloud SQL limits, triggering BigQuery migration planning.
