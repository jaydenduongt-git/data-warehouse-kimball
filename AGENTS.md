# PMK Kimball Data Warehouse (`data-warehouse-kimball`) — Agent Contract

## Context & Baseline
- **Platform:** `pmk_dw` on Google Cloud SQL for PostgreSQL (`analytics` target schema), Python ELT, `dbt-core` transformations/tests, Cloud Run Jobs.
- **Upstream Ingestion:** `../ingestion/pmk_dw_preprod/` (inspect its `sql/migrations/` and `common/` before referencing any source table or column).
- **Business Timezone:** `Asia/Ho_Chi_Minh`.
- **Standard & Governance:** Follow [PMK_KIMBALL_STANDARD_v1.md](docs/standard/PMK_KIMBALL_STANDARD_v1.md), [decisionRegister.md](docs/governance/decisionRegister.md), and the subagent roles in [.agents/AGENTS_CATALOG.md](.agents/AGENTS_CATALOG.md).

## Non-Negotiable Rules
1. **English `camelCase` Everywhere:** Use English `camelCase` for all target schemas, tables, columns, dbt models, keys, and fields (e.g., `factSalesLines`, `customerSk`, `sourceSystem`). Quote mixed-case identifiers in PostgreSQL. Keep raw source names unchanged in the raw/source-preserving layer only.
2. **Never Invent Columns or Policies:** Mark any unverified source column or API behavior **VERIFY AGAINST LIVE SCHEMA/SOURCE**. Never silently decide discount allocation, return-to-invoice linkage, currency conversion, COGS, inventory valuation, source precedence, or identity-matching rules — record options for stakeholder sign-off.
3. **Kimball & SCD Integrity:** Declare atomic grain before measures; never mix header and line grains; join facts to SCD Type 2 dimensions via point-in-time surrogate-key lookups (`validFrom`/`validTo`), never `isCurrent = true`.
4. **Vietnamese UTF-8 Preservation:** Store and transport Vietnamese text as UTF-8 end to end; never strip diacritics or transliterate display values.
5. **Live-Proof Completion Gate:** Never claim completion without observed output from `make check` (plus dbt/SQL/DB verification when applicable) after the final edit. Never touch `staging` or `prod` without explicit authorization.
6. **Mandatory Post-Approval Finish:** Once the user approves changes, autonomously complete implementation, `make check`/tests, commit, and verified reporting end-to-end without stopping halfway.
