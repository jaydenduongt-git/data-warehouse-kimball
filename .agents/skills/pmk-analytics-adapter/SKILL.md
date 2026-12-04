---
name: pmk-analytics-adapter
description: PMK-specific adapter for the data-warehouse-kimball analytics schema: KiotViet/Sheets/dim_date source rules, Asia/Ho_Chi_Minh timezone, Vietnamese UTF-8, and DEC-001..007 gates.
---

# PMK Analytics Warehouse Adapter

Use alongside `kimball-data-modeling` and `dbt-engineering` when working in `data-warehouse-kimball`.

## PMK-Specific Rules

1. **Schema & Upstream Boundary:**
   - Target mart schema is `analytics` (`stg`, `int`, `quarantine`, `analytics`, `sem` via `macros/generate_schema_name.sql`).
   - Upstream raw tables live in `../ingestion/pmk_dw_preprod/` (`preProd`/`dev`). Never reference legacy `mv*` or `vwBi*` views in `dbt` sources (`models/staging/pmkDwSources.yml`).
2. **Naming, Time & Vietnamese Text:**
   - Quote every mixed-case English `camelCase` identifier in PostgreSQL (`"factSalesLines"."customerSk"`).
   - Interpret naive KiotViet timestamps as `Asia/Ho_Chi_Minh` (`toHcmTimestamptz`) and derive `dateKey` (`toDateKey`).
   - Preserve UTF-8 Vietnamese diacritics end to end.
3. **Governance & Pre-Build Gates:**
   - Check [decisionRegister.md](../../../docs/governance/decisionRegister.md) (`DEC-001`–`007`) and [lessons.md](references/lessons.md) before modeling `factSalesLines` or `factReturnLines`.
   - Verify with `make check dbt-parse sql-lint` after the final edit.
