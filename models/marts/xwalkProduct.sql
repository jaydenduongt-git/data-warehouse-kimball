SELECT
    pw."crosswalkId",
    pw."companyCode",
    pw."kiotProductCode",
    p."productSk",
    p."productId",
    pw."fastProductCode",
    pw."fastProductName",
    pw."vatRate",
    pw."mappingStatus",
    pw."matchMethod",
    pw."isCurrent",
    pw."updatedAt"
FROM {{ ref('stgAcctProductCrosswalk') }} AS pw
INNER JOIN {{ ref('dimProduct') }} AS p
    ON p."productCode" = pw."kiotProductCode"
WHERE pw."isCurrent" = TRUE
