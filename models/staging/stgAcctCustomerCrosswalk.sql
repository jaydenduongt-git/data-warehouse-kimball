SELECT
    cw."crosswalkId"::BIGINT AS "crosswalkId",
    cw."companyCode"::TEXT AS "companyCode",
    NULLIF(TRIM(cw."kiotCustomerCode"), '')::TEXT AS "kiotCustomerCode",
    cw."kiotCustomerName"::TEXT AS "kiotCustomerName",
    NULLIF(TRIM(cw."fastCustomerCode"), '')::TEXT AS "fastCustomerCode",
    cw."fastCustomerName"::TEXT AS "fastCustomerName",
    cw."buyerType"::TEXT AS "buyerType",
    cw."legalName"::TEXT AS "legalName",
    CASE
        WHEN NULLIF(TRIM(cw."taxCode"), '') IS NOT NULL
        THEN '***' || RIGHT(TRIM(cw."taxCode"), 4)
        ELSE NULL
    END AS "maskedTaxCode",
    cw."mappingStatus"::TEXT AS "mappingStatus",
    cw."matchMethod"::TEXT AS "matchMethod",
    COALESCE(cw."isCurrent", TRUE) AS "isCurrent",
    {{ toHcmTimestamptz('COALESCE(cw."updatedAt", cw."createdAt")') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'acctCustomerCrosswalk') }} AS cw
WHERE cw."crosswalkId" IS NOT NULL
