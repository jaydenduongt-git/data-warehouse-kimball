---
name: analytics-and-bi-engineering
description: Build governed semantic views, certify BI KPI definitions, run parallel-run parity reconciliations, tune BI query latency, and manage legacy view deprecation. Use for BI semantic layers, KPI implementation, or cutover parity.
---

# Analytics & BI Engineering

Use this skill when implementing semantic views (`sem*`), certifying KPIs, or migrating BI dashboards without breaking executive numbers.

## Workflow

1. **Lock KPI & grain contracts first:** Confirm numerator/denominator formulas, filters (`reportingStatus = 'included'`), timezone (`Asia/Ho_Chi_Minh`), and accountable owner before writing semantic SQL.
2. **Design clean semantic exposure (`sem*`):**
   - Expose human-readable, PII-masked, BI-ready views with explicit `lastLoadedAt` freshness metadata.
   - Keep heavy transformations in `int*`/`mart`, not in BI tool custom SQL.
3. **Run parallel-run parity before cutover:**
   - Reconcile new `sem*` models against legacy views (counts, totals, edge slices) over a defined parallel-run window (`0.00` unexplained delta).
   - Communicate changes, keep rollback/compatibility views ready, and set deprecation dates.
4. **Verify with live proof:** Run SQL/dbt parity checks and BI-role (`bi_reader`) query tests after the final edit and report exact observed deltas.

## Hard Boundaries

- Never silently change a certified KPI definition without owner sign-off and parity reconciliation.
- Never grant BI consumers direct access to raw or quarantine tables.
- Never assume or guess unverified state, schemas, or results; cite only observed evidence.
