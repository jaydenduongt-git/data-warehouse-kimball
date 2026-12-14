SELECT
    rd."id"::BIGINT AS "returnDetailId",
    rd."returnId"::BIGINT AS "returnId",
    rd."productId"::BIGINT AS "productId",
    rd."productCode"::TEXT AS "productCode",
    COALESCE(rd."quantity", 0)::NUMERIC(18, 4) AS "quantity",
    COALESCE(rd."price", 0)::NUMERIC(18, 2) AS "unitPrice",
    COALESCE(rd."subTotal", 0)::NUMERIC(18, 2) AS "returnSubTotal",
    COALESCE(rd."AllocationDiscount", 0)::NUMERIC(18, 2) AS "allocatedReturnDiscount",
    {{ toHcmTimestamptz('rd."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'returnDetails') }} AS rd
WHERE rd."id" IS NOT NULL
  AND rd."returnId" IS NOT NULL
