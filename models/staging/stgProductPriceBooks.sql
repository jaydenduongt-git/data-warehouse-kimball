SELECT
    ppb."priceBookId"::BIGINT AS "priceBookId",
    ppb."productId"::BIGINT AS "productId",
    ppb."priceBookName"::TEXT AS "priceBookName",
    COALESCE(ppb."isActive", TRUE) AS "isActive",
    {{ toHcmTimestamptz('ppb."startDate"') }} AS "startDate",
    {{ toHcmTimestamptz('ppb."endDate"') }} AS "endDate",
    COALESCE(ppb."price", 0)::NUMERIC(18, 2) AS "priceVnd",
    {{ toHcmTimestamptz('ppb."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'productPriceBooks') }} AS ppb
WHERE ppb."priceBookId" IS NOT NULL
  AND ppb."productId" IS NOT NULL
