# PMK Data Asset Register (Placeholder)

| Asset Name | Layer / Schema | Owner | Grain / Purpose | Classification | Quality / Freshness SLA | Status |
|---|---|---|---|---|---|---|
| `dimDate` | `analytics` | Data Platform | 1 row per calendar date (Gregorian + fiscal + Vietnamese lunar/Tet) | Internal | Daily / Static | Placeholder |
| `dimCustomer` | `analytics` | Sales / CRM | 1 row per customer SCD2 version (`customerSk`) | Confidential (PII) | Daily | Placeholder |
| `dimProduct` | `analytics` | Operations | 1 row per product SCD2 version (`productSk`) | Internal | Daily | Placeholder |
| `factSalesLines` | `analytics` | Finance / Sales | 1 row per invoice line item (`VERIFY AGAINST LIVE SCHEMA/SOURCE`) | Confidential | Daily | Placeholder |
| `factReturnLines` | `analytics` | Finance / Sales | 1 row per return line item (`VERIFY AGAINST LIVE SCHEMA/SOURCE`) | Confidential | Daily | Placeholder |
| `projectReportingRules` | `analytics` / `seeds` | Finance / Governance | Effective-dated reporting eligibility rules per project/process | Internal | On change | Placeholder |
