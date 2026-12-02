---
name: kimball-data-modeling
description: Design and review Kimball dimensional models, enterprise bus matrices, conformed dimensions, SCD Type 2 history, and grain-safe dbt/SQL marts. Use for star schemas, fact/dimension design, or warehouse modeling standards.
---

# Kimball Data Modeling

Use this skill for dimensional modeling, star-schema design, conformed dimensions, Slowly Changing Dimensions (SCD), and warehouse standards.

## Workflow

1. **Inspect live sources first:** Verify actual source tables, columns, keys, and sample values from the repository, dbt project, or live schema before proposing DDL or SQL. Mark any unverified column or API behavior **VERIFY AGAINST LIVE SCHEMA/SOURCE** — never invent fields.
2. **Apply Kimball's 4-step design:**
   - Select the **business process** (add new processes to an extensible Enterprise Bus Matrix without forcing unrelated domains into one wide fact).
   - Declare the exact atomic **grain** before adding any foreign keys or measures. Never mix header and line grains or repeat header totals on line rows.
   - Identify **conformed dimensions** (`dimDate`, `dimCustomer`, `dimProduct`, etc.) with clear ownership, crosswalk/MDM precedence, and a single unknown-member convention.
   - Identify **facts** (transaction, periodic snapshot, accumulating snapshot, or factless) and classify measures as additive, semi-additive, or non-additive.
3. **Enforce temporal & SCD integrity:**
   - Use **SCD Type 2** (`validFrom`, `validTo`, `isCurrent`, deterministic row-hash) with **point-in-time surrogate-key lookups** on facts (`eventTime >= validFrom AND eventTime < validTo`). Do not join historical facts on `isCurrent = true`.
   - Normalize local timestamps with explicit business timezone (`TIMESTAMPTZ`) and mandatory half-open `[start, end)` intervals.
   - Preserve UTF-8 diacritics in display columns; keep any search-normalized comparison column separate.
4. **Separate reporting eligibility from data quality:**
   - Keep structurally invalid/malformed rows in quarantine, not in facts.
   - Apply effective-dated reporting eligibility rules (`reportingStatus`: `included` / `excluded` / `review`) rather than scattering hard-coded filters across marts.
5. **Verify with live proof before done:**
   - Run dbt/SQL compile, uniqueness, not-null, relationship, and grain-reconciliation checks (source-to-mart counts and totals) against the target dev database or fixture, and cite observed output. See [kimball-checklist.md](references/kimball-checklist.md).

## Hard Boundaries

- Never silently decide discount allocation, return-to-invoice linkage, currency conversion, COGS, inventory valuation, or identity-matching precedence; record options and require stakeholder sign-off.
- Never claim zero-change cross-engine portability (e.g., PostgreSQL to BigQuery); document engine-specific syntax and quoting tradeoffs explicitly.
