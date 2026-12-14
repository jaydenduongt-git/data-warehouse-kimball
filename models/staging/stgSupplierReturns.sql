SELECT
    sr."returnDate"::DATE AS "returnDate",
    (TO_CHAR(sr."returnDate", 'YYYYMMDD'))::INTEGER AS "returnDateKey",
    {{ toHcmTimestamptz('sr."returnTimestamp"') }} AS "returnAt",
    sr."branchNameNorm"::TEXT AS "branchName",
    sr."returnCode"::TEXT AS "returnCode",
    sr."supplierCode"::TEXT AS "supplierCode",
    sr."supplierName"::TEXT AS "supplierName",
    sr."returnedBy"::TEXT AS "returnedBy",
    sr."createdBy"::TEXT AS "createdBy",
    sr."notes"::TEXT AS "notes",
    COALESCE(sr."grossReturnAmount", 0)::NUMERIC(18, 2) AS "grossReturnAmountVnd",
    COALESCE(sr."discountAmount", 0)::NUMERIC(18, 2) AS "headerDiscountAmountVnd",
    COALESCE(sr."supplierPayableAmount", 0)::NUMERIC(18, 2) AS "supplierPayableAmountVnd",
    sr."productCode"::TEXT AS "productCode",
    COALESCE(sr."quantity", 0)::NUMERIC(18, 4) AS "quantity",
    COALESCE(sr."returnPrice", 0)::NUMERIC(18, 2) AS "returnPriceVnd",
    COALESCE(sr."lineDiscount", 0)::NUMERIC(18, 2) AS "lineDiscountVnd",
    COALESCE(sr."lineDiscountPct", 0)::NUMERIC(8, 4) AS "lineDiscountPct",
    COALESCE(sr."lineTotal", 0)::NUMERIC(18, 2) AS "lineTotalVnd",
    sr."statusNorm"::TEXT AS "statusLabel",
    sr."status"::TEXT AS "statusRaw",
    {{ toHcmTimestamptz('sr."refreshDate"') }} AS "updatedAt"
FROM {{ source('pmkDwRaw', 'factSupplierReturnsDedup') }} AS sr
WHERE sr."returnCode" IS NOT NULL
  AND sr."productCode" IS NOT NULL
