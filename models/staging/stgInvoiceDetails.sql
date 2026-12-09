SELECT
    d."detailId"::BIGINT AS "detailId",
    d."invoiceId"::BIGINT AS "invoiceId",
    d."productId"::BIGINT AS "productId",
    d."productCode"::TEXT AS "productCode",
    d."productName"::TEXT AS "productName",
    COALESCE(d."quantity", 0)::NUMERIC(18, 4) AS "quantity",
    COALESCE(d."price", 0)::NUMERIC(18, 2) AS "unitPrice",
    COALESCE(d."subTotal", 0)::NUMERIC(18, 2) AS "grossAmount",
    COALESCE(d."discount", 0)::NUMERIC(18, 2) AS "lineDiscount",
    {{ toHcmTimestamptz('d."updatedDate"') }} AS "updatedAt"
FROM {{ source('pmkDwRaw', 'invoiceDetails') }} AS d
WHERE d."detailId" IS NOT NULL
  AND d."invoiceId" IS NOT NULL
