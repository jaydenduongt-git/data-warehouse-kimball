SELECT
    pi."productId"::BIGINT AS "productId",
    pi."branchId"::INTEGER AS "branchId",
    COALESCE(pi."onHand", 0)::NUMERIC(18, 4) AS "onHandQty",
    COALESCE(pi."cost", 0)::NUMERIC(18, 2) AS "unitCostVnd",
    COALESCE(pi."onOrder", 0)::NUMERIC(18, 4) AS "onOrderQty",
    COALESCE(pi."reserved", 0)::NUMERIC(18, 4) AS "reservedQty",
    pi."minQuality"::NUMERIC(18, 4) AS "minQuality",
    pi."maxQuality"::NUMERIC(18, 4) AS "maxQuality",
    {{ toHcmTimestamptz('pi."updatedDate"') }} AS "snapshotDate"
FROM {{ source('pmkDwRaw', 'productInventories') }} AS pi
WHERE pi."productId" IS NOT NULL
  AND pi."branchId" IS NOT NULL
