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
