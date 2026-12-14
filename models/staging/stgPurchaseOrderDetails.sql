SELECT
    pod."detailId"::INTEGER AS "purchaseOrderDetailId",
    pod."purchaseOrderId"::BIGINT AS "purchaseOrderId",
    pod."productId"::BIGINT AS "productId",
    pod."ProductCode"::TEXT AS "productCode",
    COALESCE(pod."quantity", 0)::NUMERIC(18, 4) AS "quantity",
    COALESCE(pod."price", 0)::NUMERIC(18, 2) AS "unitPriceVnd",
    COALESCE(pod."quantity", 0)::NUMERIC(18, 4) * COALESCE(pod."price", 0)::NUMERIC(18, 2) AS "grossLineVnd",
    pod."batchId"::BIGINT AS "batchId",
    pod."batchName"::TEXT AS "batchName",
    pod."expireDate"::DATE AS "expireDate",
    {{ toHcmTimestamptz('COALESCE(pod."updatedDate", pod."createdDate")') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'purchaseOrderDetails') }} AS pod
WHERE pod."detailId" IS NOT NULL
  AND pod."purchaseOrderId" IS NOT NULL
