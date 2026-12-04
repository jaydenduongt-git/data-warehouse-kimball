# PMK End-to-End Delivery & Value Ledger

> **WIP Limit:** Keep at most **2 active initiatives** in `Build` / `Parity` simultaneously. Never mark `Realized` without 30-day observed adoption or measured ROI evidence.

| ID | Initiative | Owner | Stage | Blocking `DEC-*` | CI / Parity Gate | Legacy Deprecation Target | 30-Day Realized Value |
|---|---|---|---|---|---|---|---|
| `DEL-001` | Phase 0: `analytics` Foundation, RBAC & CI | Data Architect | **Done** (`5491865`) | None (Phase 0) | `make check dbt-parse sql-lint` (`9/9` tests) | N/A | Foundation ready for Phase 1 |
| `DEL-002` | Phase 1 MVP: `factSalesLines` + `factReturnLines` + `sem*` | Finance / Data | **Blocked (`DEC-001`..`007`)** | `DEC-001`..`DEC-007` (`Open`) | Pending live schema + `0.00` parity vs `mvSalesReturnsDetail` | `vwBiSalesReturnsDetail` (14d parallel run) | Pending 30d post-cutover |
| `DEL-003` | Phase 2: Inventory Movements & Daily Snapshot | Ops / Data | **Planned** | Pending Phase 1 | Pending | `vwBiDailyInventoryMovements` | Pending |
