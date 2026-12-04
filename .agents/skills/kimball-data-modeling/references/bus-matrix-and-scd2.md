# Enterprise Bus Matrix & PostgreSQL SCD2 Reference

## 1. PostgreSQL `camelCase` Quoting Rule
- PostgreSQL folds unquoted identifiers to lowercase (`factSalesLines` -> `factsaleslines`).
- Quote every mixed-case schema, table, and column identifier in PostgreSQL DDL, dbt SQL, and tests (e.g., `"factSalesLines"."customerSk"`).
- Isolate PostgreSQL-only constructs (`DISTINCT ON`, `ILIKE`, JSONB operators, `BRIN`) in staging/intermediate helpers if BigQuery portability is planned.

## 2. SCD Type 2 Point-in-Time Surrogate Key Pattern
- Dimension columns: `"customerSk"`, `"sourceSystem"`, `"sourceCustomerId"`, `"validFrom"`, `"validTo"`, `"isCurrent"`, `"recordHash"`.
- Use half-open `[validFrom, validTo)` intervals normalized to `TIMESTAMPTZ` from `Asia/Ho_Chi_Minh`.
- Fact lookup join:
  ```sql
  LEFT JOIN "analytics"."dimCustomer" AS d
    ON f."sourceSystem" = d."sourceSystem"
   AND f."sourceCustomerId" = d."sourceCustomerId"
   AND f."eventAt" >= d."validFrom"
   AND f."eventAt" < d."validTo"
  ```
- Fall back to a single documented unknown-member surrogate key when no version matches.
