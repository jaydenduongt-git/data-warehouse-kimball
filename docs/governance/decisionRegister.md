# PMK Stakeholder Decision Register

> **Rule:** Never silently decide any item below in SQL or Python. Record the approved option and approver before implementing affected `analytics` models.

| ID | Topic | Approved Option (Phase 1) | Impacted Models | Owner | Status |
|---|---|---|---|---|---|
| DEC-001 | Discount & surcharge header-to-line allocation | Proportional by gross line amount (approved by Thinh Duong, 2026-12-07) | `factSalesLines` | Finance / BI | Signed-off |
| DEC-002 | Return-to-invoice linkage | Strict `invoiceId` match + explicit unlinked flag (approved by Thinh Duong, 2026-12-07) | `factReturnLines` | Finance / Ops | Signed-off |
| DEC-003 | Currency & exchange-rate date | VND-only baseline for Phase 1 (approved by Thinh Duong, 2026-12-07) | `factSalesLines`, `factPurchaseOrderLines` | Finance | Signed-off |
| DEC-004 | COGS & inventory valuation method | KiotViet snapshot cost baseline (approved by Thinh Duong, 2026-12-07) | `factSalesLines`, `factInventoryDailySnapshot` | Finance / Accounting | Signed-off |
| DEC-005 | API vs. spreadsheet source precedence | API authoritative; imports backfill pre-cutoff/missing history only (approved by Thinh Duong, 2026-12-07) | `stg*`, `int*`, `dimCustomer`, `factSalesLines` | Data Owner / Ops | Signed-off |
| DEC-006 | Project identity mapping | Canonical `dimProject` mapping with explicit `Unassigned` fallback (approved by Thinh Duong, 2026-12-07) | `dimProject`, all facts | Finance / PM | Signed-off |
| DEC-007 | Project reporting eligibility rules | `included` / `excluded` / `review` rules; semantic views filter `included` only (approved by Thinh Duong, 2026-12-07) | `projectReportingRules`, `sem*` | Finance / BI | Signed-off |
| DEC-K08 | Crosswalk & import precedence | Accounting crosswalk override > API > `*_imports` backfill; unmatched rows route to `qUnmatchedCrosswalk` + `-1` unknown member (approved by Thinh Duong, 2026-12-14) | `xwalk*`, `qUnmatchedCrosswalk` | Data / MDM | Signed-off |
| DEC-K09 | SCD2 history & reporting mode | Track SCD2 on Customer (`snapCustomer`) and Product (`snapProduct`); default BI views to as-was with optional current attributes (approved by Thinh Duong, 2026-12-14) | `snapCustomer`, `snapProduct`, `dim*` | BI / Ops | Signed-off |
| DEC-K10 | Inventory snapshot cutoff | Persistent daily capture at `23:59:59 Asia/Ho_Chi_Minh`, carrying forward unchanged balances (approved by Thinh Duong, 2026-12-14) | `factInventoryDailySnapshot` | Ops / BI | Signed-off |
| DEC-K11 | Tax, surcharge & combo allocation | Proportional allocation by net line amount for combos/taxes/surcharges consistent with DEC-001 (approved by Thinh Duong, 2026-12-14) | `factSalesLineTaxes`, `factSalesLineCombos` | Finance / BI | Signed-off |
| DEC-K12 | Lifecycle milestones & return costing | Define milestone timestamps for `factPreOrderLifecycle` / `factPurchaseOrderLifecycle`; use KiotViet cost baseline per DEC-004 (approved by Thinh Duong, 2026-12-14) | `fact*Lifecycle`, `factSupplierReturnLines` | Finance / Ops | Signed-off |
| DEC-K13 | PII & RBAC visibility | Mask phone/tax/bank account (last 4 digits) and exclude salary from `analytics`/`sem`; restrict `analytics_ro` to `sem*` only (approved by Thinh Duong, 2026-12-14) | `dimUser`, `dimBankAccount`, `rbac_analytics.sql` | Security / BI | Signed-off |
