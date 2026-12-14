SELECT
    po."id"::BIGINT AS "purchaseOrderId",
    po."code"::TEXT AS "purchaseOrderCode",
    {{ toHcmTimestamptz('po."purchaseDate"') }} AS "purchaseDate",
    {{ toDateKey('po."purchaseDate"') }} AS "purchaseDateKey",
    po."branchId"::INTEGER AS "branchId",
    po."supplierId"::BIGINT AS "supplierId",
    COALESCE(NULLIF(TRIM(po."supplierCode"), ''), 'SUP-' || COALESCE(po."supplierId"::TEXT, 'UNKNOWN'))::TEXT AS "supplierCode",
    po."supplierName"::TEXT AS "supplierName",
    po."purchaseById"::BIGINT AS "purchaseByUserId",
    COALESCE(po."discountRatio", 0)::NUMERIC(8, 4) AS "discountRatio",
    COALESCE(po."total", 0)::NUMERIC(18, 2) AS "totalVnd",
    COALESCE(po."totalTax", 0)::NUMERIC(18, 2) AS "totalTaxVnd",
    po."statusId"::INTEGER AS "statusId",
    {{ toHcmTimestamptz('po."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'purchaseOrders') }} AS po
WHERE po."id" IS NOT NULL
