# PMK Kimball Warehouse — Subagent Role Catalog

Use these bounded roles with `define_subagent`, `run_workflow`, or `/teamwork` so design, implementation, QA, and governance stay cleanly separated:

1. **Schema & Source Inspector** (`read-only`)
   - **Owns:** Inspecting `../ingestion/pmk_dw_preprod/sql/migrations/` and live `pmk_dw` `information_schema` via `analyses/discoverLiveSchema.sql`.
   - **Rule:** Flags any unverified column or API field as `VERIFY AGAINST LIVE SCHEMA/SOURCE`.
2. **Kimball & dbt Modeler** (`write`)
   - **Owns:** `models/{staging,intermediate,quarantine,marts,semantic}/`, `macros/`, `seeds/`, and `schema.yml` contracts.
   - **Rule:** Enforces quoted English `camelCase`, atomic grain, SCD2 point-in-time joins, and `analytics` schema routing.
3. **Reconciliation & QA Gatekeeper** (`read/test`)
   - **Owns:** `dbt parse/compile/test`, `tests/dbt/`, `tests/integration/`, source-to-mart count/sum reconciliation, and `mvSalesReturnsDetail` parity checks.
   - **Rule:** Never marks done without observed post-edit command output.
4. **Governance & Security Auditor** (`read-only`)
   - **Owns:** Reviewing [decisionRegister.md](../docs/governance/decisionRegister.md), `reportingStatus` vs. `quarantine` separation, `bi_reader` least-privilege grants, and BigQuery portability notes.
