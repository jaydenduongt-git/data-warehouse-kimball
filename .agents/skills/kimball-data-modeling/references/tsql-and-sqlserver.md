# MS SQL Server (T-SQL) Kimball & Vietnamese Reference

## 1. Timezone & Half-Open Intervals
- Interpret naive local timestamps as `Asia/Ho_Chi_Minh`:
  ```sql
  CAST(srcTime AS DATETIME2(3)) AT TIME ZONE 'SE Asia Standard Time'  -- returns DATETIMEOFFSET (+07:00)
  ```
- Derive `dateKey` (`INT`): `CAST(CONVERT(CHAR(8), CAST(eventAt AT TIME ZONE 'SE Asia Standard Time' AS DATE), 112) AS INT)`.
- Use half-open `[validFrom, validTo)` intervals (`DATETIMEOFFSET(3)`).

## 2. Vietnamese Text: Extraction & Manipulation (Zero Mojibake)
- **Column types:** Use `NVARCHAR(...)` (never `VARCHAR` unless SQL Server 2019+ `_UTF8` collation is verified).
- **T-SQL literals:** Always prefix string literals with **`N'...'`** (e.g., `N'Nguyễn Văn A'`); unprefixed `'...'` silently strips Vietnamese diacritics to `?` on non-UTF-8 collations.
- **Python `pyodbc` / ODBC 18 extraction:** Explicitly configure Unicode encoding/decoding (`SQL_WCHAR` / `utf-16le` on `pyodbc`) and run a Vietnamese diacritic round-trip test (`N'Công ty TNHH — Đặng Thị Thúy'`) before production loads.
- **Files & Unicode normalization:** Use `utf-8-sig` for Excel-compatible CSV exports (never `cp1252`/`latin1`), and normalize comparison keys (`NFC`) separately while preserving original display text (`customerName`).
- **Search vs. Identity:** Keep accent-insensitive search columns (`COLLATE Vietnamese_100_CI_AI_SC_UTF8`) separate from display columns; never use accent-insensitive matching as customer identity matching.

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
