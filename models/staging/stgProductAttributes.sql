SELECT
    pa."productId"::BIGINT AS "productId",
    TRIM(pa."attributeName")::TEXT AS "attributeName",
    TRIM(pa."attributeValue")::TEXT AS "attributeValue",
    {{ toHcmTimestamptz('pa."updatedDate"') }} AS "updatedAt"
FROM {{ source('pmkDwRaw', 'productAttributes') }} AS pa
WHERE pa."productId" IS NOT NULL
  AND NULLIF(TRIM(pa."attributeName"), '') IS NOT NULL
