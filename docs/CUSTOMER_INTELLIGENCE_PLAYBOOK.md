# PMK Foods Customer Intelligence & Replenishment Playbook

**Last Updated:** 2026-12-14  
**Repository:** `portfolios/pmk-foods/domains/data-platform/data-warehouse-kimball`  
**Baseline Implementation Commit:** `32217d98c80d4b87f237072bdabd9634878cc1fc` (`main`)  
**Status:** Stages 1–8 implemented, verified on local Docker PostgreSQL, and 3-model peer reviewed.

---

## 1. Where We Left Off

Everything for **Customer Intelligence, Purchase Cadence, SKU Replenishment, Rolling-Origin Backtesting, and Credit-Aware Sales Call Queue** is built, tested, and pushed to `origin/main`.

### Verified Local Warehouse State (`analytics` / `int` / `sem`)
| Layer | Model | Verified Rows | Role |
|---|---|---:|---|
| Intermediate | `int.intCustomerPurchaseDays` | `961,810` | Distinct Vietnam purchase days, `validGapSeq` `MEDIAN(8)` cadence, rolling `7d`/`28d`/`90d` counts, canonical `cadenceConfidence` |
| Intermediate | `int.intCustomerSkuPurchaseDays` | `2,207,085` | Canonical master-product rollup, base-unit normalization (`DEC-K32`), `skuCadenceDays`, `estimatedDailyUsage` |
| Mart | `analytics.factCustomerSkuCadenceMonthly` | `2,562,895` | Sparse `customerSk × canonicalProductSk × yearMonth` SKU replenishment & `suggestedReorderQtyBase` |
| Mart | `analytics.factCustomerMonthly` | `486,202` | Customer-month snapshot with cadence, reminder status, and zero-fanout scalar SKU roll-ups |
| Mart | `analytics.factCadenceBacktest` | `921,477` | Rolling-origin historical backtest (`med8` vs `roll28` vs `hybrid`) |
| Semantic | `sem.semCustomerCallQueue` | `3,875` | Daily sales call queue (`397` P1, `1,944` P2, `1,534` P3) with `maskedPhone`, `creditReviewRequired`, and top 3 due SKUs |
| Semantic | `sem.semCustomerLifecycleMonthly` | `486,202` | Full customer lifecycle + cadence + receivables context |
| Semantic | `sem.semCustomerSkuCadenceMonthly` | `2,562,895` | BI view for SKU replenishment |
| Semantic | `sem.semCadenceBacktestSummary` | Summary view | Conditional accuracy (`MAE`, `MedAE`, `Within ±2d`, `Early/Late` rates) |

### Backtest Evidence (`921,231` scored cycles)
- **`med8` (`MEDIAN(last 8 valid gaps)`):** `MAE = 2.38d`, `MedAE = 1.00d`, `80.66%` within `±2` days.
- **`hybrid`:** `MAE = 2.64d`.
- **`roll28`:** `MAE = 2.77d`.

---

## 2. End-to-End Architecture Flow

```mermaid
flowchart LR
    A["factCustomerOrders + factReturnLines"] --> B["intCustomerPurchaseDays (customerSk x purchaseDate)"]
    C["factSalesLines + dimProduct"] --> D["intCustomerSkuPurchaseDays (customerSk x canonicalProductSk x purchaseDate)"]
    D --> E["factCustomerSkuCadenceMonthly (sparse customer x SKU x month)"]
    B --> F["factCadenceBacktest"]
    B --> G["factCustomerMonthly (customerSk x yearMonth)"]
    E -->|pre-aggregated scalar rollups| G
    F --> H["semCadenceBacktestSummary"]
    E --> I["semCustomerSkuCadenceMonthly"]
    G --> J["semCustomerLifecycleMonthly"]
    G --> K["semCustomerCallQueue (1 row/customer)"]
    E -->|top 3 DUE/CALL_NOW SKUs| K
```

---

## 3. Core Business Rules & Governance (`DEC-K13`, `DEC-K30`–`DEC-K32`)

1. **`DEC-K30` — Primary Cadence & Grace Period:**
   - One behavioral purchase occasion per customer per `Asia/Ho_Chi_Minh` calendar day.
   - Valid gaps exclude churn breaks (`> 90d` Retail, `> 180d` B2B) and are sequenced independently (`validGapSeq`) so churn gaps never shrink the 8-gap window.
   - `nextExpectedPurchaseDate = lastPurchaseDate + CEIL(cadenceDays)`.
   - `graceDays = GREATEST(1, ROUND(cadenceDays * 0.25))`.
   - `callReminderStatus = LAPSED` requires `daysSinceLastOrder > GREATEST(14, ROUND(cadenceDays * 3))` (protects daily buyers over short breaks/Tết) or `lifecycleState = 'CHURNED'`.
2. **`DEC-K31` — Credit Review Trigger:**
   - `creditReviewRequired = (COALESCE(debtDays, 0) > 30 AND COALESCE(currentCustomerOwedVnd, 0) > 0)`.
   - No fabricated invoice due dates.
3. **`DEC-K32` — Canonical SKU Base-Unit Normalization & Replenishment:**
   - `quantityBase = quantity * CASE WHEN COALESCE(conversionValue, 1) > 0 THEN conversionValue ELSE 1 END`.
   - Carry-forward begins at `thirdPurchaseDate` (no retroactive historical leakage) and extends to `GREATEST(180, ROUND(GREATEST(maxCoverageDays, maxCadenceDays) * 3) + 30)` capped at `todayDate`.
   - `skuReminderStatus` checks `NOT_DUE` (`asOfDate < nextSkuExpectedDate`) before `LAPSED` so customers with large stocked-up purchases are not marked lapsed while coverage remains.
4. **`DEC-K13` — Privacy:**
   - Semantic views expose `maskedPhone` only; raw phone numbers are never surfaced.

---

## 4. Lessons Hardened During 3-Model Peer Review

Two independent review rounds (Claude Code + Codex) caught and verified fixes for:
1. **Valid-gap indexing (`validGapSeq`):** Filtering `WHERE validGapDays IS NOT NULL` before taking `LAG(..., 1..7)` prevents churn gaps from truncating the 8-gap window.
2. **Single `cadenceConfidence` source of truth:** Computed once in `intCustomerPurchaseDays` and shared by `factCustomerMonthly` and `factCadenceBacktest` so backtest accuracy matches production `P1` routing.
3. **Data-freshness `asOfDate` cap:** `hcmToday` is capped at `MAX(purchaseDate)` and applied to all source aggregations (`orders`, `returns`, `purchaseDays`) so stale loads or future-dated rows never distort metrics.
4. **Call-queue hygiene:** `WIN_BACK` (`LAPSED`) is bounded to `<= 365` days since last order, and `top3DueSkus` aligns strictly with `DUE` / `CALL_NOW` counts.
5. **Backward compatibility:** Preserved `lastOrderAtAsOfMonthEnd` alongside `lastOrderDateAsOfMonthEnd`.

---

## 5. How to Re-Run & Verify Locally

### Unit Tests, Lint & SQL Dialect Gate
```bash
make -C portfolios/pmk-foods/domains/data-platform/data-warehouse-kimball check
```

### Full dbt Build (Local Docker PostgreSQL on `127.0.0.1:5433`)
Run from repo root using `pmk_dw_preprod` local DB config (`preProd` -> `analytics`/`int`/`sem`):
```bash
.venv/bin/dbt build --profiles-dir . --target dev --select intCustomerPurchaseDays+ intCustomerSkuPurchaseDays+
```
*(Set `PMK_DW_HOST`, `PMK_DW_PORT`, `PMK_DW_DB`, `PMK_DW_USER`, `PMK_DW_PASSWORD`, `PMK_DW_SOURCE_SCHEMA=preProd`, `PMK_DW_SCHEMA=analytics`.)*

---

## 6. Next Steps (Where to Resume)

1. **BI / Looker Studio Dashboards:** Connect Looker Studio to `sem.semCustomerCallQueue` (daily sales action list), `sem.semCustomerLifecycleMonthly` (lifecycle & cadence trends), `sem.semCustomerSkuCadenceMonthly` (SKU reorder opportunities), and `sem.semCadenceBacktestSummary` (prediction accuracy monitoring). Remember: never `SUM(currentCustomerOwedVnd)` across multiple months in `semCustomerLifecycleMonthly`.
2. **HR & Attendance Integration:** Resume HR attendance modeling when ready (deferred in prior session).
3. **Production Deployment (When Authorized):** Follow `AGENTS.md` Tier 3 approval gate before deploying `data-warehouse-kimball` changes to `staging` or `prod`.
