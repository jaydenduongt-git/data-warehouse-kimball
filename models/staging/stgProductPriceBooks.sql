SELECT
    ppb."priceBookId"::BIGINT AS "priceBookId",
    ppb."productId"::BIGINT AS "productId",
    ppb."priceBookName"::TEXT AS "priceBookName",
    COALESCE(ppb."isActive", TRUE) AS "isActive",
    {{ toHcmTimestamptz('ppb."startDate"') }} AS "startAt",
    {{ toHcmTimestamptz('ppb."endDate"') }} AS "endAt",
    COALESCE(ppb."price", 0)::NUMERIC(18, 2) AS "priceVnd",
    {{ toHcmTimestamptz('ppb."updatedDate"') }} AS "updatedAt"
FROM {{ source('pmkDwRaw', 'productPriceBooks') }} AS ppb
WHERE ppb."priceBookId" IS NOT NULL
  AND ppb."productId" IS NOT NULL
