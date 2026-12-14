SELECT
    'customer' AS "entityType",
    cw."crosswalkId",
    cw."companyCode",
    cw."kiotCustomerCode" AS "sourceCode",
    cw."fastCustomerCode" AS "targetCode",
    'Unmatched kiotCustomerCode in dimCustomer' AS "rejectReason",
    cw."updatedDate"
FROM {{ ref('stgAcctCustomerCrosswalk') }} AS cw
LEFT JOIN {{ ref('dimCustomer') }} AS c
    ON c."customerCode" = cw."kiotCustomerCode"
WHERE cw."isCurrent" = TRUE
  AND c."customerSk" IS NULL

UNION ALL

SELECT
    'product' AS "entityType",
    pw."crosswalkId",
    pw."companyCode",
    pw."kiotProductCode" AS "sourceCode",
    pw."fastProductCode" AS "targetCode",
    'Unmatched kiotProductCode in dimProduct' AS "rejectReason",
    pw."updatedDate"
FROM {{ ref('stgAcctProductCrosswalk') }} AS pw
LEFT JOIN {{ ref('dimProduct') }} AS p
    ON p."productCode" = pw."kiotProductCode"
WHERE pw."isCurrent" = TRUE
  AND p."productSk" IS NULL
