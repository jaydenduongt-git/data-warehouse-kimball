SELECT
    c."id"::BIGINT AS "comboLineId",
    c."invoiceId"::BIGINT AS "invoiceId",
    c."productId"::BIGINT AS "productId",
    c."productCode"::TEXT AS "productCode",
    COALESCE(c."quantity", 0)::NUMERIC(18, 4) AS "quantity",
    COALESCE(c."price", 0)::NUMERIC(18, 2) AS "unitPriceVnd",
    COALESCE(c."subTotal", 0)::NUMERIC(18, 2) AS "subTotalVnd",
    COALESCE(c."taxAmount", 0)::NUMERIC(18, 2) AS "taxAmountVnd",
    {{ toHcmTimestamptz('COALESCE(c."updatedDate", c."createdDate")') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'invoiceDetailCombos') }} AS c
WHERE c."id" IS NOT NULL
