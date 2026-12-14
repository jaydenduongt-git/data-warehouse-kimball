SELECT
    cw."crosswalkId",
    cw."companyCode",
    cw."kiotCustomerCode",
    c."customerSk",
    cw."fastCustomerCode",
    cw."fastCustomerName",
    cw."buyerType",
    cw."legalName",
    cw."maskedTaxCode",
    cw."mappingStatus",
    cw."matchMethod",
    cw."isCurrent",
    cw."updatedDate"
FROM {{ ref('stgAcctCustomerCrosswalk') }} AS cw
INNER JOIN {{ ref('dimCustomer') }} AS c
    ON c."customerCode" = cw."kiotCustomerCode"
WHERE cw."isCurrent" = TRUE
