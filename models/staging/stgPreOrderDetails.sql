SELECT
    pod."detailId"::BIGINT AS "preOrderDetailId",
    pod."orderId"::BIGINT AS "preOrderId",
    pod."productId"::BIGINT AS "productId",
    pod."productCode"::TEXT AS "productCode",
    COALESCE(pod."isMaster", FALSE) AS "isMaster",
    COALESCE(pod."quantity", 0)::NUMERIC(18, 4) AS "quantity",
    COALESCE(pod."price", 0)::NUMERIC(18, 2) AS "unitPriceVnd",
    COALESCE(pod."discount", 0)::NUMERIC(18, 2) AS "discountVnd",
    COALESCE(pod."subTotal", 0)::NUMERIC(18, 2) AS "subTotalVnd",
    {{ toHcmTimestamptz('pod."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'preOrderDetails') }} AS pod
WHERE pod."detailId" IS NOT NULL
  AND pod."orderId" IS NOT NULL
