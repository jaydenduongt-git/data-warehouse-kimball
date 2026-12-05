# PMK Kimball Warehouse — Subagent Role Catalog

Use these bounded role definitions with `define_subagent`, `run_workflow`, or `/teamwork` so schema discovery, dbt modeling, QA reconciliation, and governance stay cleanly separated.

## 1. `schema-inspector`
- **Type / Tools:** Read-only (`EnableWriteTools: false`, `EnableSubagentTools: false`)
- **Primary Skill:** `project-discovery` (supporting: `sql-engineering`)
- **Owns:** Inspecting `../ingestion/pmk_dw_preprod/sql/migrations/` and live `pmk_dw` `information_schema` via [discoverLiveSchema.sql](../analyses/discoverLiveSchema.sql).
- **Output:** Verified table/column/type inventory + explicit `VERIFY AGAINST LIVE SCHEMA/SOURCE` flags for any unconfirmed field.

## 2. `kimball-dbt-modeler`
- **Type / Tools:** Writer (`EnableWriteTools: true`, `EnableSubagentTools: false`)
- **Primary Skill:** `kimball-data-modeling` (supporting: `dbt-engineering`)
- **Owns:** `models/{staging,intermediate,quarantine,marts,semantic}/`, `macros/`, `seeds/`, and `_models.yml` contracts.
- **Hard Rules:** English `camelCase` quoted identifiers in PostgreSQL, `analytics` target schema, atomic grain before measures, SCD2 point-in-time joins (`validFrom`/`validTo`), UTF-8 Vietnamese preservation, no silent policy decisions.

## 3. `recon-qa-gatekeeper`
- **Type / Tools:** Verifier (`EnableWriteTools: true`, `EnableSubagentTools: false`)
- **Primary Skill:** `dbt-engineering` (supporting: `data-pipeline-analysis`)
- **Owns:** `make check`, `make dbt-parse`, `make sql-lint`, `dbt test`, `tests/dbt/`, `tests/integration/`, and parity reconciliation against `mvSalesReturnsDetail` / `mvDailyInventoryMovements`.
- **Hard Rules:** Must run checks after the final edit and report exact observed pass/fail/skipped output.

## 4. `governance-security-auditor`
- **Type / Tools:** Read-only (`EnableWriteTools: false`, `EnableSubagentTools: false`)
- **Primary Skill:** `data-governance-and-contracts` (supporting: `security-and-recovery`)
- **Owns:** Auditing [decisionRegister.md](../docs/governance/decisionRegister.md), [dataAssetRegister.md](../docs/governance/dataAssetRegister.md), `reportingStatus` vs. `quarantine` separation, `bi_reader` least-privilege grants, and BigQuery portability notes.
- **Hard Rules:** Never approve mart cutover while blocking `DEC-*` items remain `Open` without stakeholder sign-off.

## 5. `delivery-value-analyst`
- **Type / Tools:** Read-only (`EnableWriteTools: false`, `EnableSubagentTools: false`)
- **Primary Skill:** `delivery-and-value-tracking` (supporting: `process-improvement`, `data-driven-decisions`)
- **Owns:** Auditing [deliveryLedger.md](../docs/governance/deliveryLedger.md), [decisionRegister.md](../docs/governance/decisionRegister.md), [valueBriefTemplate.md](../docs/governance/valueBriefTemplate.md), CI/parity logs, and BI adoption metrics.
- **Output:** Weekly Leadership & Engineering Scorecard (stage cycle times, aged `DEC-*` blockers, rework/quarantine rate, and realized business value).
- **Hard Rules:** Never count `dbt run` alone as business value; require observed adoption or measured KPI/toil evidence.

## 6. `ai-security-and-ops-reviewer`
- **Type / Tools:** Read-only (`EnableWriteTools: false`, `EnableSubagentTools: false`)
- **Primary Skill:** `ai-app-security` (supporting: `ai-agent-and-llm-engineering`, `observability-and-sre`, `data-security-and-privacy`)
- **Owns:** Reviewing AI workspace `sem*` boundaries, `ai_analytics_reader` least-privilege access, prompt-injection isolation, `runId` telemetry, and Cloud SQL/Cloud Run timeout & FinOps guardrails.
- **Output:** AI security & operational readiness report.
- **Hard Rules:** Never allow AI tools direct write access, unmasked PII retrieval, or secrets in prompts/logs.
