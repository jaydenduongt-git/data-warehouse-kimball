SELECT
    c."companyId"::INTEGER AS "companyId",
    c."companyCode"::TEXT AS "companyCode",
    c."companyName"::TEXT AS "companyName",
    CASE
        WHEN NULLIF(TRIM(c."taxCode"), '') IS NOT NULL
        THEN '***' || RIGHT(TRIM(c."taxCode"), 4)
        ELSE NULL
    END AS "maskedTaxCode",
    COALESCE(c."isActive", TRUE) AS "isActive",
    bcm."branchId"::BIGINT AS "branchId",
    bcm."kiotvietCompanyId"::INTEGER AS "kiotvietCompanyId",
    kv."kiotvietRetailerCode"::TEXT AS "kiotvietRetailerCode",
    kv."kiotvietCompanyName"::TEXT AS "kiotvietCompanyName",
    bcm."effectiveFrom"::DATE AS "effectiveFrom",
    bcm."effectiveTo"::DATE AS "effectiveTo",
    {{ toHcmTimestamptz('COALESCE(bcm."createdAt", c."createdDate")') }} AS "createdDate"
FROM {{ source('pmkDwRaw', 'acctCompany') }} AS c
LEFT JOIN {{ source('pmkDwRaw', 'acctBranchCompanyMap') }} AS bcm
    ON bcm."companyId" = c."companyId"
LEFT JOIN {{ source('pmkDwRaw', 'acctKiotvietCompany') }} AS kv
    ON kv."kiotvietCompanyId" = bcm."kiotvietCompanyId"
WHERE c."companyId" IS NOT NULL
