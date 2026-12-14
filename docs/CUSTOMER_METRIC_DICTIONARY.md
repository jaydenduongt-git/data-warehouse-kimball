# PMK Foods Customer Intelligence & Replenishment Metric Dictionary

**Status:** Active (Stages 1–8)
**Governance Decisions:** `DEC-K13` (PII masking), `DEC-K30` (Primary `MEDIAN(last 8 valid gaps)` cadence & grace period), `DEC-K31` (Credit review `debtDays > 30 AND customerOwedVnd > 0`), `DEC-K32` (SKU base-unit normalization & replenishment)
**Business Timezone:** `Asia/Ho_Chi_Minh`

---

## 1. Model Grain & Responsibilities

| Model | Physical Grain | Role |
|---|---|---|
| `intCustomerPurchaseDays` | `customerSk × purchaseDate` | Distinct Vietnam calendar purchase days, rolling 7d/28d/90d counts, valid inter-purchase gaps, and `MEDIAN(8)` cadence |
| `intCustomerSkuPurchaseDays` | `customerSk × canonicalProductSk × purchaseDate` | Normalized base-unit daily SKU purchases, cycle daily usage, and SKU-level cadence |
| `factCustomerMonthly` | `customerSk × yearMonth` | Monthly customer snapshot: lifecycle, cadence, reminders, and pre-aggregated scalar SKU summaries (zero fanout) |
| `factCustomerSkuCadenceMonthly` | `customerSk × canonicalProductSk × yearMonth` | Sparse monthly SKU replenishment snapshot with carry-forward for active/overdue SKUs |
| `factCadenceBacktest` | `customerSk × purchaseDate` | Rolling-origin historical backtest comparing `med8`, `roll28`, and `hybrid` estimators |
| `semCustomerLifecycleMonthly` | `customerSk × yearMonth` | BI semantic view for customer lifecycle, cadence, and receivables context |
| `semCustomerSkuCadenceMonthly` | `customerSk × canonicalProductSk × yearMonth` | BI semantic view for SKU-level replenishment and suggested reorder quantities |
| `semCustomerCallQueue` | `customerSk` (1 row per eligible customer, latest month) | Actionable daily sales call queue with `P1/P2/P3` priority, top 3 due SKUs, and credit review flags |
| `semCadenceBacktestSummary` | `evalYearMonth × customerType × cadenceConfidence` | Aggregated backtest accuracy (`MAE`, `MedAE`, `Within ±2d`, `Early/Late` reminder rates) |

---

## 2. Governed Metric Definitions

### Purchase Occasions & Cadence (`factCustomerMonthly` / `semCustomerLifecycleMonthly`)
- **`monthPurchaseDays`** *(Additive within month; semi-additive across customers)*: Count of distinct Vietnam calendar dates (`Asia/Ho_Chi_Minh`) with at least one qualifying lifecycle order (`isQualifyingLifecycleOrder = TRUE`) in `yearMonth`.
- **`rolling7dPurchaseDays` / `rolling28dPurchaseDays` / `rolling90dPurchaseDays`** *(Non-additive snapshot)*: Count of distinct purchase days in the trailing 7, 28, or 90 calendar days ending at `asOfDate`. Never sum across months.
- **`cadenceDays`** *(Non-additive; use MEDIAN/AVG weighted by eligible customers in BI)*: `MEDIAN(last 8 valid inter-purchase gaps)` as of `lastPurchaseDate <= asOfDate`, where valid gaps satisfy `1 <= gapDays <= churnThresholdDays` (`90` Retail, `180` B2B). `NULL` if fewer than 3 lifetime purchase days.
- **`purchasesPerWeek` / `purchasesPerMonth`** *(Non-additive)*: `7.0 / cadenceDays` and `30.0 / cadenceDays` when `cadenceDays > 0`, else `NULL`.
- **`purchaseFrequencyLabel`**: Mutually exclusive segment derived from `cadenceDays` and `lifetimePurchaseDays`: `7x/week`, `5-6x/week`, `3-4x/week`, `2x/week`, `1x/week`, `2-3x/month`, `1x/month`, `EVERY_2_3_MONTHS`, `IRREGULAR`, `ONE_TIME`, `INSUFFICIENT_HISTORY`.
- **`cadenceConfidence`**: Canonical definition in `intCustomerPurchaseDays` shared by `factCustomerMonthly` and `factCadenceBacktest`: `HIGH` (`validGapCount8 >= 5` and `gapStdDev8 <= cadenceDays * 0.5`), `MEDIUM` (`validGapCount8 >= 3` and `gapStdDev8 <= cadenceDays * 0.8`), else `LOW`.

### Customer Reminder Intelligence (`factCustomerMonthly` / `semCustomerCallQueue`)
- **`asOfDate`**: `LEAST(monthEndDate, todayDate)` where `todayDate` is capped at the latest loaded `purchaseDate` in Vietnam timezone (`Asia/Ho_Chi_Minh`) so stale loads never trigger false overdue alerts.
- **`nextExpectedPurchaseDate`**: `lastPurchaseDate + CEIL(cadenceDays)`.
- **`graceDays`**: `GREATEST(1, ROUND(cadenceDays * 0.25))` (`DEC-K30`).
- **`callReminderDate`**: `nextExpectedPurchaseDate + graceDays`.
- **`daysOverdue`**: `GREATEST(0, asOfDate - callReminderDate)` when `callReminderDate` is non-null.
- **`callReminderStatus`**:
  - `NO_CADENCE`: `cadenceDays IS NULL`
  - `LAPSED`: `lifecycleState = 'CHURNED'` or `(asOfDate - lastPurchaseDate) > GREATEST(14, ROUND(cadenceDays * 3))`
  - `CALL_NOW`: `asOfDate >= callReminderDate`
  - `DUE`: `asOfDate >= nextExpectedPurchaseDate` and `< callReminderDate`
  - `NOT_DUE`: `asOfDate < nextExpectedPurchaseDate`

### SKU Replenishment (`factCustomerSkuCadenceMonthly` / `semCustomerSkuCadenceMonthly`)
- **`quantityBase`**: `quantity * CASE WHEN COALESCE(conversionValue, 1) > 0 THEN conversionValue ELSE 1 END` (`DEC-K32`).
- **`estimatedDailyUsage`**: `MEDIAN(previousPurchaseQtyBase / daysUntilNextPurchase)` across valid completed cycles for the customer-SKU pair.
- **`estimatedCoverageDays`**: `lastSkuQtyBase / estimatedDailyUsage`.
- **`nextSkuExpectedDate`**: `lastSkuPurchaseDate + ROUND(estimatedCoverageDays)`.
- **`suggestedReorderQtyBase`**: `ROUND(estimatedDailyUsage * GREATEST(skuCadenceDays, 1))` when both are present, else `lastSkuQtyBase`.
- **`skuReminderStatus`**: Evaluates `NOT_DUE` (`asOfDate < nextSkuExpectedDate`) before `LAPSED` (`(asOfDate - lastSkuPurchaseDate) > GREATEST(90, ROUND(GREATEST(estimatedCoverageDays, skuCadenceDays) * 3))`) so large stocked-up purchases are never misclassified as lapsed while coverage remains.
- **Customer-level SKU roll-ups on `factCustomerMonthly`**: `monthDistinctSkuCount`, `dueSkuCount`, `overdueSkuCount`, `earliestSkuReminderDate`, `nextExpectedSkuDate`, `highConfidenceDueSkuCount` (aggregated before joining so customer-month grain is strictly preserved).

### Credit-Aware Call Queue (`semCustomerCallQueue`)
- **`currentCustomerOwedVnd`** *(Non-additive customer-level balance)*: Exposed on `semCustomerCallQueue` (1 row per customer) and `semCustomerLifecycleMonthly`; **never sum `currentCustomerOwedVnd` across multiple months** in BI.
- **`creditReviewRequired`** (`DEC-K31`): `COALESCE(debtDays, 0) > 30 AND COALESCE(currentCustomerOwedVnd, 0) > 0`.
- **`recommendedAction`**: `CREDIT_REVIEW` > `WIN_BACK` (`LAPSED`) > `REORDER_REMINDER` (`CALL_NOW` / `DUE`) > `SKU_REPLENISHMENT` (`dueSkuCount > 0`) > `MANUAL_REVIEW`.
- **`callPriority`**: `P1` (credit review required, or `CALL_NOW` with `HIGH` confidence / overdue SKUs / `>= 50M VND` lifetime revenue), `P2` (`CALL_NOW` / `DUE` / due or overdue SKUs), `P3` (`LAPSED` win-back or manual review).
- **Privacy (`DEC-K13`)**: Only `maskedPhone` is exposed in semantic views; raw phone numbers are never surfaced.
