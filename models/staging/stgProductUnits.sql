SELECT
    pu."id"::BIGINT AS "unitId",
    pu."productId"::BIGINT AS "productId",
    pu."code"::TEXT AS "unitCode",
    pu."name"::TEXT AS "unitProductName",
    pu."unit"::TEXT AS "unitName",
    COALESCE(pu."conversionValue", 1)::NUMERIC(18, 4) AS "conversionValue",
    COALESCE(pu."basePrice", 0)::NUMERIC(18, 2) AS "basePriceVnd",
    COALESCE(pu."price", 0)::NUMERIC(18, 2) AS "priceVnd",
    {{ toHcmTimestamptz('pu."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'productUnits') }} AS pu
WHERE pu."id" IS NOT NULL
  AND pu."productId" IS NOT NULL
