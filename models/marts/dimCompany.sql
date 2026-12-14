SELECT DISTINCT
    MD5(CAST("companyId" AS VARCHAR)) AS "companySk",
    "companyId",
    "companyCode",
    "companyName",
    "maskedTaxCode",
    "isActive",
    CURRENT_TIMESTAMP AS "loadedDate"
FROM {{ ref('stgAcctCompanies') }}
