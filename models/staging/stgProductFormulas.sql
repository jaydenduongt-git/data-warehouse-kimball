SELECT
    pf."productId"::BIGINT AS "productId",
    pf."materialId"::BIGINT AS "materialId",
    pf."materialCode"::TEXT AS "materialCode",
    pf."materialName"::TEXT AS "materialName",
    COALESCE(pf."quantity", 0)::NUMERIC(18, 4) AS "quantity",
    COALESCE(pf."materialPrice", 0)::NUMERIC(18, 2) AS "materialPriceVnd",
    COALESCE(pf."basePrice", 0)::NUMERIC(18, 2) AS "basePriceVnd",
    COALESCE(pf."price", 0)::NUMERIC(18, 2) AS "priceVnd",
    {{ toHcmTimestamptz('pf."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'productFormulas') }} AS pf
WHERE pf."productId" IS NOT NULL
  AND pf."materialId" IS NOT NULL
