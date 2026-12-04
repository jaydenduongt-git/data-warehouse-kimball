# PMK Kimball Data Modeling Standard v1.0 (Placeholder)

> **Status:** Draft Placeholder — Pending live schema verification and stakeholder sign-off on [decisionRegister.md](../governance/decisionRegister.md).

## 1. Executive Overview & Scope
- **Target Schema:** `analytics` (marts), with `stg`, `int`, `quarantine`, and `sem` supporting layers on `pmk_dw` (Google Cloud SQL for PostgreSQL).
- **Baseline Stack:** Python ELT (`../ingestion/pmk_dw_preprod/`) + PostgreSQL + `dbt-core` + Cloud Run Jobs (`Asia/Ho_Chi_Minh`).
- **Framework Alignment Matrix:** Placeholder for Kimball, DAMA-DMBOK, EDM Council DCAM/CDMC, NIST AI RMF, and APQC PCF mapping (version/date to be verified against official sources before sign-off).

## 2. Warehouse Architecture & Source Ingestion
- `raw` (upstream `pmk_dw_preprod` `dev`/`preProd`/`prod`) -> `stg` (view) -> `int` (ephemeral) -> `quarantine` (table) / `analytics` (table) -> `sem` (view).

## 3. Naming, Keys, Types, Language & Time
- English `camelCase` identifiers everywhere in target layers (explicitly quoted in PostgreSQL).
- UTF-8 end-to-end for Vietnamese text; preserve diacritics in display columns.
- Naive local timestamps interpreted as `Asia/Ho_Chi_Minh` -> `TIMESTAMPTZ`; half-open `[start, end)` intervals.

## 4. Enterprise Model & Bus Matrix
- See [enterpriseBusMatrix.md](../governance/enterpriseBusMatrix.md).

## 5. Fact & Dimension Design Rules
- Atomic grain declared before measures; SCD Type 2 via point-in-time surrogate keys (`validFrom`/`validTo`).
- `reportingStatus` (`included`/`excluded`/`review`) governed via `projectReportingRules`; malformed rows routed to `quarantine`.

## 6. Governance, Security, Privacy & Data Quality
- See [dataAssetRegister.md](../governance/dataAssetRegister.md) and [decisionRegister.md](../governance/decisionRegister.md).
- Least-privilege roles: `dbt_runner` vs. `bi_reader` (read-only on approved `analytics`/`sem` objects).

## 7. Operations, Resilience, Performance & Portability
- PostgreSQL-specific constructs (`DISTINCT ON`, `ILIKE`, JSONB operators, BRIN) isolated from `analytics`/`sem` where BigQuery portability is required.

## 8. Process Improvement & AI Workspace
- Read-only AI access via governed `sem*` views and least-privilege roles.

## 9. End-to-End Python, PostgreSQL & dbt Implementation
- Pending live schema discovery (`analyses/discoverLiveSchema.sql`) and stakeholder sign-offs.

## 10. Technology Options & Recommendation
- Current baseline: Python + PostgreSQL + `dbt-core` + Cloud Run Jobs; BigQuery migration trigger documented in [ADR-001](../adr/001_kimball_architecture_baseline.md).

## 11. Delivery Plan & Acceptance
- **Phase 1 MVP:** `dimDate`, `dimBranch`, `dimCompany`, `dimCustomer`, `dimProduct`, `factSalesLines`, `factReturnLines`, `projectReportingRules`, and parity reconciliation against `mvSalesReturnsDetail`.
