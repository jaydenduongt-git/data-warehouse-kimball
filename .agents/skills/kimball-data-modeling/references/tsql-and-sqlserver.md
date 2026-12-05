# MS SQL Server (T-SQL) Kimball & Vietnamese Reference

## 1. Timezone & Half-Open Intervals
- Interpret naive local timestamps as `Asia/Ho_Chi_Minh`:
  ```sql
  CAST(srcTime AS DATETIME2(3)) AT TIME ZONE 'SE Asia Standard Time'  -- returns DATETIMEOFFSET (+07:00)
  ```
- Derive `dateKey` (`INT`): `CAST(CONVERT(CHAR(8), CAST(eventAt AT TIME ZONE 'SE Asia Standard Time' AS DATE), 112) AS INT)`.
- Use half-open `[validFrom, validTo)` intervals (`DATETIMEOFFSET(3)`).

## 2. Vietnamese UTF-8 & Collation
- Use `NVARCHAR(...)` (never `VARCHAR` unless `_UTF8` collation is verified on SQL Server 2019+).
- Preserve diacritics in display columns; keep any accent-insensitive search column separate (`COLLATE Vietnamese_100_CI_AI_SC_UTF8` or derived column).

## 3. SCD Type 2 & Surrogate Keys
- Deterministic row hash: `CONVERT(CHAR(64), HASHBYTES('SHA2_256', CONCAT_WS('|', ...)), 2)`.
- Point-in-time fact lookup:
  ```sql
  LEFT JOIN [analytics].[dimCustomer] AS d
    ON f.[sourceSystem] = d.[sourceSystem]
   AND f.[sourceCustomerId] = d.[sourceCustomerId]
   AND f.[eventAt] >= d.[validFrom]
   AND f.[eventAt] <  d.[validTo]
  ```
