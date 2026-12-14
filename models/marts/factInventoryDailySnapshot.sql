-- DEC-003: VND-only baseline ('VND')
-- DEC-004: KiotViet snapshot cost baseline (productInventories.cost)
-- DEC-K10: Persistent daily snapshot in Asia/Ho_Chi_Minh
{{
    config(
        materialized='incremental',
        unique_key='"inventorySnapshotSk"',
        on_schema_change='sync_all_columns'
    )
}}

WITH "snapshotKey" AS (
    SELECT {{ toDateKey("(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Ho_Chi_Minh')") }} AS "snapshotDateKey"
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
    pi."snapshotDate",
    CURRENT_TIMESTAMP AS "loadedDate"
FROM {{ ref('stgProductInventories') }} AS pi
CROSS JOIN "snapshotKey" AS sk
