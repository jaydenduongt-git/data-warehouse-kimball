SELECT
    d."detailId"::BIGINT AS "detailId",
    d."invoiceId"::BIGINT AS "invoiceId",
    d."productId"::BIGINT AS "productId",
    d."productCode"::TEXT AS "productCode",
    d."productName"::TEXT AS "productName",
    COALESCE(d."quantity", 0)::NUMERIC(18, 4) AS "quantity",
    COALESCE(d."price", 0)::NUMERIC(18, 2) AS "unitPrice",
    ROUND(COALESCE(d."price", 0) * COALESCE(d."quantity", 0), 2)::NUMERIC(18, 2) AS "grossBeforeLineDiscountVnd",
    ROUND(
        COALESCE(
            d."subTotal",
            (COALESCE(d."price", 0) - COALESCE(d."discount", 0)) * COALESCE(d."quantity", 0)
        ),
        2
    )::NUMERIC(18, 2) AS "grossAmount",
    COALESCE(d."discount", 0)::NUMERIC(18, 2) AS "lineDiscount",
    ROUND(COALESCE(d."discount", 0) * COALESCE(d."quantity", 0), 2)::NUMERIC(18, 2) AS "lineDiscountTotalVnd",
    COALESCE(d."discountRatio", 0)::NUMERIC(10, 4) AS "discountRatio",
    {{ toHcmTimestamptz('d."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'invoiceDetails') }} AS d
WHERE d."detailId" IS NOT NULL
  AND d."invoiceId" IS NOT NULL
