SELECT
    pt."id"::INTEGER AS "poTaxLineId",
    pt."detailId"::INTEGER AS "purchaseOrderDetailId",
    pt."purchaseOrderId"::BIGINT AS "purchaseOrderId",
    pt."taxId"::INTEGER AS "taxId",
    COALESCE(pt."detailTax", 0)::NUMERIC(18, 2) AS "detailTaxVnd",
    {{ toHcmTimestamptz('pt."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'purchaseOrderDetailTaxes') }} AS pt
WHERE pt."id" IS NOT NULL
