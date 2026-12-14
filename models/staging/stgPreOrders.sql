SELECT
    po."id"::BIGINT AS "preOrderId",
    po."code"::TEXT AS "preOrderCode",
    {{ toHcmTimestamptz('po."purchaseDate"') }} AS "orderDate",
    {{ toDateKey('po."purchaseDate"') }} AS "orderDateKey",
    po."branchId"::INTEGER AS "branchId",
    po."soldById"::BIGINT AS "soldByUserId",
    po."customerId"::BIGINT AS "customerId",
    COALESCE(NULLIF(TRIM(po."customerCode"), ''), 'WALKIN')::TEXT AS "customerCode",
    COALESCE(po."total", 0)::NUMERIC(18, 2) AS "totalVnd",
    COALESCE(po."totalPayment", 0)::NUMERIC(18, 2) AS "totalPaymentVnd",
    COALESCE(po."discount", 0)::NUMERIC(18, 2) AS "discountVnd",
    po."status"::INTEGER AS "statusCode",
    po."statusValue"::TEXT AS "statusLabel",
    COALESCE(po."usingCod", FALSE) AS "usingCod",
    po."priceBookId"::BIGINT AS "priceBookId",
    po."paymentMethodLabel"::TEXT AS "paymentMethodLabel",
    {{ toHcmTimestamptz('COALESCE(po."modifiedDate", po."updatedDate", po."createdDate")') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'preOrders') }} AS po
WHERE po."id" IS NOT NULL
