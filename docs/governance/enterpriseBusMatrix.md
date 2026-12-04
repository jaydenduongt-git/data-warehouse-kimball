# PMK Enterprise Bus Matrix (Placeholder)

> **Status:** Draft Placeholder — Confirm source relationships against live `pmk_dw` schema before modeling.

| Business Process | Phase | `dimDate` | `dimBranch` | `dimCompany` | `dimProject` | `dimCustomer` | `dimProduct` | `dimSupplier` | `dimEmployee` | `dimChannel` | `dimCampaign` |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Sales (`factSalesLines`) | Phase 1 (MVP) | X | X | X | X | X | X | | X | X | |
| Customer Returns (`factReturnLines`) | Phase 1 (MVP) | X | X | X | X | X | X | | X | X | |
| Inventory Movements (`factInventoryMovements`) | Phase 1/2 | X | X | X | | | X | | | | |
| Daily Inventory Snapshot (`factInventoryDailySnapshot`) | Phase 2 | X | X | X | | | X | | | | |
| Purchasing (`factPurchaseOrderLines`) | Phase 2 | X | X | X | | | X | X | X | | |
| Lead Funnel (`factLeadConversionFunnel`) | Phase 2 | X | X | | X | X | | | X | X | X |
| Marketing Spend (`factMarketingSpend`) | Phase 2+ | X | | X | X | | | | | X | X |
| Finance / HR / IT / AI Ops | Future | X | | X | X | | | | X | | |
