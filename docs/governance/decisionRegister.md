# PMK Stakeholder Decision Register (Placeholder)

> **Rule:** Never silently decide any item below in SQL or Python. Record the approved option and approver before implementing affected `analytics` models.

| ID | Topic | Options to Decide | Impacted Models | Owner | Status |
|---|---|---|---|---|---|
| DEC-001 | Discount & surcharge header-to-line allocation | Proportional by gross line amount vs. net amount vs. separate header line | `factSalesLines` | Finance / BI | Open |
| DEC-002 | Return-to-invoice linkage | Strict `invoiceId` match vs. fallback customer+product window vs. unlinked flag | `factReturnLines` | Finance / Ops | Open |
| DEC-003 | Currency & exchange-rate date | VND-only baseline vs. multi-currency transaction + rate-date lookup | `factSalesLines`, `factPurchaseOrderLines` | Finance | Open |
| DEC-004 | COGS & inventory valuation method | KiotViet snapshot cost vs. weighted average vs. FIFO | `factSalesLines`, `factInventoryDailySnapshot` | Finance / Accounting | Open |
| DEC-005 | API vs. spreadsheet source precedence | `invoices` API authoritative over `invoices_imports` (and `customers` vs `customers_imports`) + cutoff rules | `stg*`, `int*`, `dimCustomer`, `factSalesLines` | Data Owner / Ops | Open |
| DEC-006 | Project identity mapping | How KiotViet/Sheets/accounting identifiers map to conformed `dimProject` | `dimProject`, all facts | Finance / PM | Open |
| DEC-007 | Project reporting eligibility rules | Initial `included` / `excluded` / `review` rules for `projectReportingRules` | `projectReportingRules`, `sem*` | Finance / BI | Open |
