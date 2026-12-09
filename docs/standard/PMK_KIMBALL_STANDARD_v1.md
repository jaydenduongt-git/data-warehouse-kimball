# PMK Kimball Data Modeling Standard v1.0

- **Version:** 1.0 (Draft for Stakeholder Sign-Off)
- **Date:** 2026-12-04
- **Target Database & Schema:** `pmk_dw` on Google Cloud SQL for PostgreSQL — `analytics` target mart schema (`stg`, `int`, `quarantine`, `analytics`, `sem`)
- **Business Timezone:** `Asia/Ho_Chi_Minh`
- **Status:** Draft awaiting sign-off on [decisionRegister.md](../governance/decisionRegister.md) (`DEC-001`–`DEC-007`) and live schema verification via [discoverLiveSchema.sql](../../analyses/discoverLiveSchema.sql)

---

## Executive Summary & One-Page Architecture Overview

PMK is refactoring its data warehouse from mixed-grain materialized views (`mvSalesReturnsDetail`, `mvDailyInventoryMovements`) and mixed naming conventions into a governed **Kimball star schema** in the `analytics` schema. This standard enables a lean team to run reliable daily ELT and BI today while onboarding new enterprise domains (accounting, marketing, marketplaces, HR, IT, and AI operations) without breaking existing BI reports.

### Normative Language
- **MUST / MUST NOT:** Mandatory rule enforced by CI, dbt tests, RBAC, or code review. Exceptions require a logged entry in [decisionRegister.md](../governance/decisionRegister.md).
- **SHOULD:** Recommended default practice unless a documented tradeoff justifies an alternative.

### Key Terms (Plain-Language Definitions)
- **Grain:** What a single row in a table represents (e.g., *one invoice line item*, never *one invoice header mixed with line items*).
- **Fact Table:** Quantitative business events or measurements (e.g., `factSalesLines`).
- **Dimension Table:** Descriptive context for filtering/grouping facts (e.g., `dimCustomer`, `dimProduct`, `dimDate`).
- **SCD Type 2 (Slowly Changing Dimension Type 2):** Preserves historical attribute changes with `validFrom` / `validTo` timestamps and point-in-time surrogate keys (`customerSk`).
- **Quarantine vs. Reporting Eligibility:** Structurally malformed rows go to `quarantine`; valid business events excluded from standard KPIs stay in `analytics` facts tagged via `reportingStatus` (`included`, `excluded`, `review`).

### One-Page Architecture Diagram

```mermaid
flowchart LR
    Src["KiotViet APIs, Sheets, dim_date"] --> Raw["Ingestion: preProd (Python ELT)"]
    Raw -->|"Source Contracts (pmkDwSources.yml)"| Stg["stg (views): cleanup, camelCase, TIMESTAMPTZ"]
    Stg --> Int["int (ephemeral): MDM crosswalks, allocations"]
    Int -->|"Malformed rows"| Quar["quarantine (tables): DQ exceptions"]
    Int -->|"Valid rows + reportingStatus"| Mart["analytics (tables): dim*, fact*, bridge*"]
    Mart --> Sem["sem (views): PII-masked, certified BI & AI"]
    Sem --> BI["BI Tools (bi_analytics_reader)"]
    Sem --> AI["AI Workspace (ai_analytics_reader)"]
```

---

## 1. Scope & Framework Alignment Matrix

- **Required for First Release (MVP):** `dimDate`, `dimBranch`, `dimCompany`, `dimCustomer`, `dimProduct`, `projectReportingRules`, `factSalesLines`, `factReturnLines`, `sem*` BI views, RBAC (`sql/rbac_analytics.sql`), and parity reconciliation against `mvSalesReturnsDetail`.
- **Later Phase:** `factInventoryMovements`, `factInventoryDailySnapshot`, `factPurchaseOrderLines`, `factLeadConversionFunnel`, `factMarketingSpend`, Finance/HR/IT/AI-ops domains, BigQuery migration, and predictive/process-mining analytics.

| Framework (Checked 2026-12-04) | Capability | PMK Artifact / Control | Status | Rationale | Owner |
|---|---|---|---|---|---|
| **Kimball Dimensional Modeling** (*The Data Warehouse Toolkit*, 3rd Ed.) | Atomic grain, conformed dimensions, SCD2, bus matrix | `analytics` star schema + [enterpriseBusMatrix.md](../governance/enterpriseBusMatrix.md) | **Adopt** | Prevents header/line double-counting and enables cross-process BI | Data Architect |
| **DAMA-DMBOK 2.0** (Revised Ed.; 3.0 in development) | Data governance, glossary, lineage, data quality | [dataAssetRegister.md](../governance/dataAssetRegister.md) + [DATA_PRODUCT_CONTRACT_TEMPLATE.md](../../DATA_PRODUCT_CONTRACT_TEMPLATE.md) | **Adapt** | Proportional governance for a lean team without heavyweight committees | Data Steward |
| **EDM Council DCAM v3.1** | Domain ownership, capability maturity | Domain-extensible bus matrix & RACI | **Adapt** | Keeps onboarding extensible across Finance, HR, Ops, Marketing | Data Platform Lead |
| **EDM Council CDMC v1.1 / v1.1.1** | Cloud RBAC, sensitive data, lineage, retention, cost | `sql/rbac_analytics.sql`, `quarantine`, `runId` lineage, Cloud SQL timeouts | **Adopt** | Protects PII (`bi_analytics_reader`) and controls Cloud SQL query cost | Security / Platform |
| **NIST AI RMF 1.0 & NIST AI 600-1** (July 2024) | GenAI risk controls, least privilege, grounding | `ai_analytics_reader` on `sem` only, human approval for mutations | **Adapt (Phased)** | AI SQL/agents read governed `sem*` views only; full AI ops deferred | AI / Platform Lead |
| **APQC PCF v8.0** | Standardized business process taxonomy | Optional reference for cross-department process naming | **Defer** | Do not force external taxonomy onto PMK operations before MVP | Ops / Process Owner |

*Note: Alignment indicates structured engineering adoption, not independent audit certification or legal compliance.*

---

## 2. Warehouse Architecture & Source Ingestion

### 2.1 Layer Responsibilities & Promotion Rules

| Schema | Layer | Materialization | Mutability | Purpose & Rules |
|---|---|---|---|---|
| `preProd` / `dev` | Raw / Ingestion | Tables (`pmk_dw_preprod`) | Append/Upsert per source contract | Source-preserving landing; Python ELT owns extraction, Bronze archives, and checkpoints. |
| `stg` | Staging | `view` | Stateless | Source cleanup, `camelCase` aliasing, naive local time -> `TIMESTAMPTZ`, UTF-8 checks. **MUST NOT** join across sources or read legacy `mv*`/`vwBi*`. |
| `int` | Intermediate | `ephemeral` | Stateless | Reusable business logic, MDM crosswalks, SCD2 hash/window prep, header-to-line allocations. |
| `quarantine` | Data Quality Quarantine | `table` | Append/Rebuild | Structurally invalid rows (missing PK, unparseable dates, invalid types) kept out of `analytics` facts. |
| `analytics` | Kimball Mart | `table` / `incremental` | Governed rebuild/merge | Conformed `dim*`, atomic `fact*`, `bridge*`, and `projectReportingRules`. |
| `sem` | Semantic Exposure | `view` | Stateless | Certified BI & AI exposure, PII masking, default `reportingStatus = 'included'` filters. |

### 2.2 Python ELT vs. dbt/SQL Boundaries
- **Python (`../ingestion/pmk_dw_preprod/`)** **MUST** own API/sheet extraction, pagination, rate-limit capping, retries with backoff, bounded batches, parameterized SQL, `runId` structured logging, and idempotent raw landing.
- **SQL / `dbt-core` (`data-warehouse-kimball`)** **MUST** own relational transformations (`stg` -> `int` -> `analytics` -> `sem`), SCD2 snapshots/lookups, and dbt tests.
- **Source Precedence (`DEC-005`, Unresolved):** Where KiotViet APIs overlap spreadsheet imports (`invoices` vs `invoices_imports`, `customers` vs `customers_imports`), precedence and cutoff dates **MUST** be signed off in [decisionRegister.md](../governance/decisionRegister.md) before merging in `int`.

---

## 3. Naming, Keys, Types, Language & Time

### 3.1 Strict English `camelCase` & PostgreSQL Quoting
- Every target schema, table, column, dbt model, key, and field in `stg`, `int`, `quarantine`, `analytics`, and `sem` **MUST** use English `camelCase` (e.g., `factSalesLines`, `customerSk`, `sourceSystem`, `sourceCustomerId`, `loadedAt`, `runId`, `recordHash`).
- **MUST NOT** use `snake_case` or Vietnamese words in target identifiers. Raw source names remain unchanged only in `preProd`/`dev` ingestion tables.
- **PostgreSQL Quoting Rule:** Because PostgreSQL folds unquoted identifiers to lowercase, all mixed-case identifiers in DDL, dbt SQL, and BI queries **MUST** be double-quoted (`"analytics"."factSalesLines"."customerSk"`). Enforced via `tests/dbt/assertCamelCaseIdentifiers.sql` and `.sqlfluff`.
- **Acronyms:** Capitalize as standard camelCase words (`uomCode`, `cogsAmount`, `vatAmount`, `apiSource`).

### 3.2 Data Types & Precision (PostgreSQL)
- **Surrogate Keys:** `BIGINT` or deterministic `TEXT` hash (`customerSk`), documented per model.
- **Money & Quantities:** `NUMERIC(18, 2)` for currency amounts (VND baseline; **VERIFY AGAINST LIVE SCHEMA/SOURCE**), `NUMERIC(18, 4)` for quantities and UoM conversion factors.
- **Timestamps & Dates:** `TIMESTAMPTZ` for all event/load timestamps; `DATE` for calendar dates; `INTEGER` (`YYYYMMDD`) for `dateKey`.

### 3.3 Vietnamese Text & UTF-8
- All Vietnamese names, addresses, product descriptions, and notes **MUST** be stored and transported as **UTF-8** end to end.
- **MUST NOT** translate, transliterate, or strip diacritics from display values.
- If accent-insensitive search is required, create a separate derived comparison column (e.g., `customerNameSearch`) and retain the original display value (`customerName`). Never treat accent-insensitive text matching as customer identity matching.

### 3.4 Timezone & Half-Open Intervals
- Naive KiotViet local timestamps **MUST** be interpreted as `Asia/Ho_Chi_Minh` and normalized to `TIMESTAMPTZ` (see `toHcmTimestamptz` in [camelCaseHelpers.sql](../../macros/camelCaseHelpers.sql)).
- Source event time (`eventAt`) **MUST** remain distinct from ingestion time (`loadedAt`).
- `dateKey` **MUST** be derived in `Asia/Ho_Chi_Minh` (`toDateKey`).
- All effective-date ranges and incremental extraction windows **MUST** use half-open `[validFrom, validTo)` intervals.

---

## 4. Enterprise Model & Bus Matrix

The warehouse uses an extensible **Enterprise Bus Matrix** ([enterpriseBusMatrix.md](../governance/enterpriseBusMatrix.md)). New departments and domains (Finance, HR/Workforce, IT, Internal Controls, Legal/Compliance, Marketing, AI Operations, Customer Journey) are onboarded as separate business-process facts sharing conformed dimensions—never forced into one wide sales fact.

### Candidate Conformed Dimensions & Relationships
- `dimDate` (from `dim_date` — Gregorian, fiscal, Vietnamese lunar/Tet; **Confirmed**)
- `dimTime` (time-of-day role-playing; **Later Phase**)
- `dimCompany` (legal/accounting entity including `acctCompany`; **Assumed — VERIFY AGAINST LIVE SCHEMA/SOURCE**)
- `dimBranch` (KiotViet operating location mapped to `dimCompany`; **Assumed — VERIFY AGAINST LIVE SCHEMA/SOURCE**)
- `dimProject` (conformed project reporting entity; **Unresolved Decision `DEC-006`**)
- `dimDepartment` (organizational hierarchy, kept distinct from data domains; **Later Phase**)
- `dimCustomer` (KiotViet `customers` + `customers_imports` + `acctCustomerCrosswalk`; **Requires Validation**)
- `dimProduct` (KiotViet `products` + `productUnits` + `acctProductCrosswalk`; **Requires Validation**)
- `dimSupplier`, `dimEmployee`, `dimChannel`, `dimCampaign` (**Phase 2+**)

*Future Cross-Functional Customer Journey:* Keep marketing spend, campaign touchpoints, leads, sales, service, and returns at their own atomic event grains linked via `customerSk`, `dateKey`, `channelSk`, `campaignSk`, and correlation IDs (`leadId`, `orderCode`), preserving attribution uncertainty and consent state.

---

## 5. Fact & Dimension Design Rules

### 5.1 Fact Tables
- Declare exact atomic **grain** before adding keys or measures. Never mix header and line grains or repeat header totals on line rows.
- **MVP Facts:** `factSalesLines` (1 row per invoice line), `factReturnLines` (1 row per return line).
- **Phase 2+ Facts:** `factInventoryMovements`, `factInventoryDailySnapshot` (semi-additive balances), `factPurchaseOrderLines`, `factLeadConversionFunnel` (accumulating snapshot), `factOrderFulfillment`.
- **Measure Classification:** Label every measure as **additive** (`lineNetAmount`, `quantity`), **semi-additive** (`onHandQuantity` across `dimDate`), or **non-additive** (`unitPrice`, `marginPct`).
- **Project-Aware Reporting Eligibility:** Stamp relevant facts with `projectKey`, `reportingStatus` (`included`, `excluded`, `review`), `reportingReasonCode`, and `reportingRuleVersion` driven by effective-dated `projectReportingRules` (never hard-coded mart filters). Unknown projects default to `review` and **MUST NOT** silently enter certified KPIs.

### 5.2 Dimensions & Crosswalks
- **SCD Type 2:** Dimensions tracking history (`dimCustomer`, `dimProduct`, `dimBranch`) **MUST** include `validFrom`, `validTo`, `isCurrent`, deterministic `recordHash`, and a single documented unknown-member surrogate key (`-1` or deterministic unknown hash).
- **Point-in-Time Joins:** Historical facts **MUST** join SCD2 dimensions using `f."eventAt" >= d."validFrom" AND f."eventAt" < d."validTo"`. **MUST NOT** join historical facts on `isCurrent = true`.
- **BOM / Formulas:** `bridgeProductFormula` models `productFormulas` relationships once verified against live source fields (**VERIFY AGAINST LIVE SCHEMA/SOURCE**).

---

## 6. Governance, Security, Privacy & Data Quality

| Role | Responsibilities (RACI Summary) | DB Role / Access |
|---|---|---|
| **Business Owner / Finance / Ops** | Approves `DEC-*` policy rules, KPI definitions, and `projectReportingRules` | No direct DB write |
| **Data Steward** | Maintains [dataAssetRegister.md](../governance/dataAssetRegister.md), glossary, source contracts | Read-only (`bi_analytics_reader`) |
| **Data Platform / dbt Engineer** | Builds Python ELT + dbt `stg`/`int`/`analytics`/`sem`, runs tests & reconciliations | `dbt_analytics_runner` (`stg`/`int`/`quarantine`/`analytics`/`sem` write; `"preProd"` raw read) |
| **BI Consumer** | Queries certified semantic views only | `bi_analytics_reader` (`sem` read-only, PII-masked, `120s` timeout) |
| **AI Agent / Workspace** | Read-only grounded queries on approved `sem*` views | `ai_analytics_reader` (`sem` read-only, `30s` timeout) |

- **Mandatory Automated Checks:** `unique`, `not_null`, `relationships`, `accepted_values`, `dbt source freshness`, `assertCamelCaseIdentifiers`, quarantine rate (`<= 5%` default gate in `src/checkPreRunGate.py`), and source-to-mart financial reconciliation.
- **Compliance & Privacy:** Sensitive HR, payroll, finance, and PII fields **MUST** be masked or excluded from `sem*` views; legal/regulatory retention questions **MUST** be routed to qualified stakeholders.

---

## 7. Operations, Resilience, Performance & Portability

- **Pre-Run & Freshness Gate:** `dbt build` **MUST** be gated by upstream `pmk_dw_preprod` run completion (`check_upstream_run_ready`) and `dbt source freshness`.
- **RPO / RTO & Backups:** Inherits Cloud SQL PITR (`< 15 min` RPO, `< 30 min` RTO) and Bronze `.jsonl.gz` replayability documented in [DR_AND_SECURITY_RUNBOOK.md](../../../ingestion/pmk_dw_preprod/docs/DR_AND_SECURITY_RUNBOOK.md).
- **CI/CD Gates:** [ci.yml](../../.github/workflows/ci.yml) runs `ruff`, Python unit/contract tests (`test_naming_and_contracts.py`, `test_checkPreRunGate.py`), `dbt deps`, `dbt parse`, and `sqlfluff`.
- **BigQuery Portability:** `analytics` and `sem` models **MUST NOT** use PostgreSQL-only constructs (`DISTINCT ON`, `ILIKE`, `::jsonb`, `->>`), enforced automatically in `tests/unit/test_naming_and_contracts.py`. Physical indexes (`B-tree` / `BRIN`) are deferred until workload baselines are measured.

---

## 8. Process Improvement & AI Workspace

- **Process Improvement:** Track cycle time, backlog/aging, return rate, and quarantine exception rate using explicit start/end timestamps (`Asia/Ho_Chi_Minh`) to surface investigation candidates—never assert root cause from metrics alone.
- **AI Workspace Governance:** AI assistants operate in read-only mode on `sem*` via `ai_analytics_reader` (`30s` timeout), must cite model/freshness/filters, must treat external/customer text as untrusted, and **MUST NOT** mutate warehouse tables or bypass human approval.

---

## 9. Implementation Blueprint & Source Inventory

Repository layout is scaffolded in `data-warehouse-kimball/`:
- `models/staging/pmkDwSources.yml` (20 upstream tables declared; columns marked **VERIFY AGAINST LIVE SCHEMA/SOURCE**).
- `macros/generate_schema_name.sql` & `macros/camelCaseHelpers.sql`.
- `sql/rbac_analytics.sql`, `src/config.py`, `src/checkPreRunGate.py`.
- `tests/unit/` (9 unit/contract tests) & `tests/dbt/assertCamelCaseIdentifiers.sql`.

*All `stg*`, `dim*`, and `fact*` SQL models remain unimplemented templates until `analyses/discoverLiveSchema.sql` is run against live `preProd` and `DEC-001`–`DEC-007` are signed off.*

---

## 10. Technology Options & Recommendation

- **Recommended Baseline (Current Scale):** Python ELT (`pmk_dw_preprod`) + Cloud SQL PostgreSQL (`pmk_dw`) + `dbt-core` (`1.9.4`) + `sqlfluff` (`3.3.1`) + Cloud Run Jobs. Minimizes operational overhead and avoids duplicating infrastructure for a lean team.
- **BigQuery Migration Trigger:** Revisit only when Cloud SQL analytical concurrency, storage, or BI query latency exceeds Cloud SQL vertical scaling limits (tracked in [ADR-001](../adr/001_kimball_architecture_baseline.md)).

---

## 11. Delivery Plan, Acceptance & Stakeholder Sign-Offs

| Phase | Scope | Acceptance Gate |
|---|---|---|
| **Phase 0 (Foundation — Done)** | Repo scaffold, `analytics` schema routing, RBAC SQL, `dbt`/`sqlfluff` CI, unit/contract tests | `make check dbt-parse sql-lint` passing (`9/9` unit tests) |
| **Phase 1 (MVP)** | Live schema discovery, `DEC-001`–`DEC-007` sign-off, `dimDate`, `dimBranch`, `dimCompany`, `dimCustomer`, `dimProduct`, `projectReportingRules`, `factSalesLines`, `factReturnLines`, `sem*` | `0` open blocking `DEC-*`, `dbt test` 100% pass, `0.00` delta vs `mvSalesReturnsDetail` |
| **Phase 2 (Operations)** | `factInventoryMovements`, `factInventoryDailySnapshot`, `factPurchaseOrderLines`, `factLeadConversionFunnel` | Source contracts signed + quarantine `< 5%` |
| **Phase 3 (Enterprise & AI)** | Accounting/FAST, Marketing, Marketplaces, HR/IT, `ai_analytics_reader` | Domain RBAC + NIST AI 600-1 eval gates |

### Decisions Required Before Phase 1 Implementation Begins
All 7 open decisions are tracked in [decisionRegister.md](../governance/decisionRegister.md):
1. **`DEC-001`:** Header-to-line discount & surcharge allocation rule (`factSalesLines`).
2. **`DEC-002`:** Return-to-invoice linkage rule (`factReturnLines`).
3. **`DEC-003`:** Currency & exchange-rate date convention.
4. **`DEC-004`:** COGS & inventory valuation method.
5. **`DEC-005`:** KiotViet API vs. spreadsheet/web-export source precedence (`invoices` vs `invoices_imports`, `customers` vs `customers_imports`).
6. **`DEC-006`:** Conformed `dimProject` identity mapping across sources.
7. **`DEC-007`:** Initial `projectReportingRules` (`included` / `excluded` / `review`) criteria.
