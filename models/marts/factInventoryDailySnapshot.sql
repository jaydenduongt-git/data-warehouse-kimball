-- DEC-003: VND-only baseline ('VND')
-- DEC-004: KiotViet snapshot cost baseline (productInventories.cost)
-- DEC-K10: Persistent daily snapshot in Asia/Ho_Chi_Minh (full_refresh disabled)
{{
    config(
        materialized='incremental',
        unique_key='"inventorySnapshotSk"',
        full_refresh=false,
        on_schema_change='sync_all_columns'
    )
}}

WITH "snapshotKey" AS (
    SELECT {{ toDateKey('CURRENT_TIMESTAMP') }} AS "snapshotDateKey"
)

SELECT
    MD5(
        sk."snapshotDateKey"::TEXT
        || '-' || pi."branchId"::TEXT
        || '-' || pi."productId"::TEXT
    ) AS "inventorySnapshotSk",
    sk."snapshotDateKey",
    pi."productId",
    pi."branchId",
    pi."onHandQty",
    pi."onOrderQty",
    pi."reservedQty",
    pi."minQuality",
    pi."maxQuality",
    pi."unitCostVnd",
    ROUND(pi."onHandQty" * pi."unitCostVnd", 2)::NUMERIC(18, 2) AS "inventoryValueVnd",
    'VND'::TEXT AS "currencyCode",
    pi."snapshotDate" AS "sourceUpdatedDate",
    CURRENT_TIMESTAMP AS "snapshotDate",
    CURRENT_TIMESTAMP AS "loadedDate"
FROM {{ ref('stgProductInventories') }} AS pi
CROSS JOIN "snapshotKey" AS sk
