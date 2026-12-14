SELECT
    pw."crosswalkId"::BIGINT AS "crosswalkId",
    pw."companyCode"::TEXT AS "companyCode",
    NULLIF(TRIM(pw."kiotProductCode"), '')::TEXT AS "kiotProductCode",
    pw."kiotProductName"::TEXT AS "kiotProductName",
    NULLIF(TRIM(pw."fastProductCode"), '')::TEXT AS "fastProductCode",
    pw."fastProductName"::TEXT AS "fastProductName",
    COALESCE(pw."vatRate", 0)::NUMERIC(8, 4) AS "vatRate",
    pw."mappingStatus"::TEXT AS "mappingStatus",
    pw."matchMethod"::TEXT AS "matchMethod",
    COALESCE(pw."isCurrent", TRUE) AS "isCurrent",
    {{ toHcmTimestamptz('COALESCE(pw."updatedAt", pw."createdAt")') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'acctProductCrosswalk') }} AS pw
WHERE pw."crosswalkId" IS NOT NULL
