SELECT
    t."id"::INTEGER AS "taxLineId",
    t."detailId"::BIGINT AS "invoiceDetailId",
    t."invoiceId"::BIGINT AS "invoiceId",
    t."taxId"::INTEGER AS "taxId",
    t."taxName"::TEXT AS "taxName",
    COALESCE(t."detailTax", 0)::NUMERIC(18, 2) AS "detailTaxVnd",
    COALESCE(t."taxValue", 0)::NUMERIC(18, 2) AS "taxValueVnd",
    COALESCE(t."taxRate", 0)::NUMERIC(8, 4) AS "taxRate",
    COALESCE(t."subTotalAfterTax", 0)::NUMERIC(18, 2) AS "subTotalAfterTaxVnd",
    {{ toHcmTimestamptz('COALESCE(t."updatedDate", t."createdDate")') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'invoiceDetailTaxes') }} AS t
WHERE t."id" IS NOT NULL
