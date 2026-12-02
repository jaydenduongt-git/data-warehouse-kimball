# Kimball Dimensional Modeling Checklist

## 1. Bus Matrix & Grain Contract
- Every business process maps to its own atomic fact table; do not merge distinct processes into a single wide table.
- Document grain in one sentence (e.g., *"One row per invoice line item on a confirmed KiotViet invoice"*).
- Header amounts (discounts, surcharges, shipping, tax) allocated to lines MUST reconcile back to the header sum.

## 2. SCD Type 2 & Point-in-Time Surrogate Keys
- Columns: `<entity>Sk` (surrogate key), `<entity>Nk` / `sourceSystem` + `source<Entity>Id`, `recordHash`, `validFrom`, `validTo`, `isCurrent`.
- Fact lookup joins on half-open intervals: `fact.eventAt >= dim.validFrom AND fact.eventAt < dim.validTo`.
- Unknown member (`-1` or deterministic hash key) must exist so inner/left joins never silently drop facts.

## 3. PostgreSQL `camelCase` vs BigQuery Portability
- PostgreSQL folds unquoted identifiers to lowercase; quote mixed-case `camelCase` identifiers consistently (`"factSalesLines"`, `"customerSk"`).
- Avoid PostgreSQL-only constructs (`DISTINCT ON`, `ILIKE`, `BRIN`, `JSONB` operators) in portable mart SQL without documenting the BigQuery equivalent (`QUALIFY ROW_NUMBER() ...`, `LOWER(...) LIKE ...`).

## 4. Required dbt / SQL Live-Proof Gates
- `unique` + `not_null` on every primary/surrogate key.
- `relationships` tests from every fact FK to its conformed dimension SK.
- Grain test: `GROUP BY <grain_keys> HAVING COUNT(*) > 1` returns 0 rows.
- Reconciliation test: mart totals match staged source totals within approved tolerance.
