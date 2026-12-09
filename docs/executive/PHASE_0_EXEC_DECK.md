---
marp: true
theme: default
paginate: true
size: 16:9
---

# PMK Kimball Data Warehouse (`analytics`)
## Phase 0 Foundation & Readiness Brief

- **Date:** 2026-12-06
- **Target Schema:** `analytics` on `pmk_dw` (Cloud SQL PostgreSQL)
- **Status:** Phase 0 Complete — Ready for Phase 1 Sign-Off

---

## 1. Executive Headline (Why We Are Doing This)

- **Problem:** Current reporting relies on mixed-grain views (`mvSalesReturnsDetail`, `mvDailyInventoryMovements`), mixed naming, and manual spreadsheet overrides.
- **Solution:** Refactor into a governed **Kimball star schema** (`analytics`) with strict atomic grain, SCD Type 2 history, and automated parity checks.
- **Result:** One trusted source of truth for Finance, Sales, Operations, and future AI analytics—without breaking current BI reports.

---

## 2. Governed Architecture (`preProd` -> `analytics` -> `sem`)

1. **`preProd` (Ingestion):** Python ELT (`pmk_dw_preprod`) extracts KiotViet APIs, Sheets, and `dim_date`.
2. **`stg` / `int` (Cleanup):** Normalizes `Asia/Ho_Chi_Minh` -> `TIMESTAMPTZ`, preserves UTF-8 Vietnamese text, applies crosswalks.
3. **`quarantine` vs. `analytics`:** Malformed rows go to `quarantine`; valid business exclusions stay in `analytics` tagged via `reportingStatus`.
4. **`sem` (BI & AI Exposure):** PII-masked, read-only views for `bi_analytics_reader` (`120s` timeout) and `ai_analytics_reader` (`30s` timeout).

---

## 3. Built-In Quality, Security & Cost Controls (Phase 0 Done)

- **Least-Privilege RBAC (`sql/rbac_analytics.sql`):** Separates `dbt_analytics_runner` from read-only BI/AI roles.
- **Automated Guards (`make check dbt-parse sql-lint`):**
  - `11/11` unit & contract tests passing (including `test_upstream_sql_covers_declared_sources` & BigQuery portability checks).
  - PostgreSQL `camelCase` identifier check (`assertCamelCaseIdentifiers.sql`) + `dbt parse` (`dbt=1.9.4`).
- **Pre-Run & Quarantine Gates (`src/checkPreRunGate.py`):** Blocks `dbt build` if upstream ingestion or freshness fails, or if quarantine exceeds `5%`.

---

## 4. Decisions Needed From Leadership Before Phase 1 Build

All **7** business rules in `docs/governance/decisionRegister.md` are `Open`:
1. **`DEC-001`:** Header-to-line discount & surcharge allocation (`factSalesLines`).
2. **`DEC-002`:** Return-to-invoice linkage (`factReturnLines`).
3. **`DEC-003`:** Currency & exchange-rate date convention.
4. **`DEC-004`:** COGS & inventory valuation method.
5. **`DEC-005`:** KiotViet API vs. Excel/Sheets precedence (`invoices` vs `invoices_imports`).
6. **`DEC-006`:** Conformed `dimProject` identity mapping.
7. **`DEC-007`:** Initial `projectReportingRules` (`included` / `excluded` / `review`).

---

## 5. Phased Roadmap & Next Step

- **Phase 0 (Done):** Foundation, RBAC, CI, source contracts, and pre-run gates.
- **Phase 1 (MVP):** Sign off `DEC-001`–`DEC-007` -> inspect live `preProd` schema -> build `dimDate`, `dimCustomer`, `dimProduct`, `factSalesLines`, `factReturnLines`, `sem*` -> **14-day parallel run (`0.00` delta vs. `mvSalesReturnsDetail`)**.
- **Phase 2+:** Inventory movements, daily snapshots, purchasing, leads, FAST Accounting, and AI workspace.
