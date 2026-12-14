-- DEC-003: VND-only baseline ('VND')
-- DEC-004: KiotViet snapshot cost baseline (productInventories.cost)
SELECT
    MD5(
        {{ toDateKey('pi."snapshotDate"') }}::TEXT
        || '-' || pi."branchId"::TEXT
        || '-' || pi."productId"::TEXT
    ) AS "inventorySnapshotSk",
    {{ toDateKey('pi."snapshotDate"') }} AS "snapshotDateKey",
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
