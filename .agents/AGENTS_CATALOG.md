# PMK Kimball Warehouse — Lean Subagent Role Catalog

4 bounded roles (see [agents/roles.json](agents/roles.json)) for `define_subagent`, `run_workflow`, or `/teamwork`:

1. **`schema-inspector`** (`read_only`) — `project-discovery` + `sql-engineering`. Verifies live `preProd` columns via `discoverLiveSchema.sql` and flags unconfirmed fields `VERIFY AGAINST LIVE SCHEMA/SOURCE`.
2. **`kimball-dbt-modeler`** (`write`: `models/`, `macros/`, `seeds/`, `snapshots/`) — `kimball-data-modeling` + `dbt-engineering` + `analytics-and-bi-engineering` + `pmk-analytics-adapter`. Builds quoted `camelCase` models in `analytics` without guessing `DEC-*` policies or using Postgres-only SQL in `marts`/`sem`.
3. **`recon-qa-gatekeeper`** (`write`: `tests/`) — `dbt-engineering` + `contract-and-integration-testing`. Runs `make check dbt-parse sql-lint`, dbt tests, and `mvSalesReturnsDetail` parity checks with observed post-edit proof.
4. **`governance-and-value-auditor`** (`read_only`) — `data-governance-and-contracts` + `data-security-and-privacy` + `delivery-and-value-tracking`. Audits `DEC-*` blockers, `bi_analytics_reader`/`ai_analytics_reader` RBAC, `deliveryLedger.md`, and 30-day realized ROI.
