SELECT
    sr."returnDate"::DATE AS "returnDate",
    (TO_CHAR(sr."returnDate", 'YYYYMMDD'))::INTEGER AS "returnDateKey",
    {{ toHcmTimestamptz('sr."returnTimestamp"') }} AS "returnAt",
    sr."branchNameNorm"::TEXT AS "branchName",
    sr."returnCode"::TEXT AS "returnCode",
    sr."supplierCode"::TEXT AS "supplierCode",
    sr."supplierName"::TEXT AS "supplierName",
    sr."productCode"::TEXT AS "productCode",
    COALESCE(sr."quantity", 0)::NUMERIC(18, 4) AS "quantity",
    COALESCE(sr."returnPrice", 0)::NUMERIC(18, 2) AS "returnPriceVnd",
    COALESCE(sr."lineDiscount", 0)::NUMERIC(18, 2) AS "lineDiscountVnd",
    COALESCE(sr."lineTotal", 0)::NUMERIC(18, 2) AS "lineTotalVnd",
    sr."statusNorm"::TEXT AS "statusLabel",
    {{ toHcmTimestamptz('sr."refreshDate"') }} AS "updatedAt"
FROM {{ source('pmkDwRaw', 'factSupplierReturnsDedup') }} AS sr
WHERE sr."returnCode" IS NOT NULL
  AND sr."productCode" IS NOT NULL
