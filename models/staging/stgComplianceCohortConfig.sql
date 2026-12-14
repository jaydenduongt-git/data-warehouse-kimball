SELECT
    c."cohortKey"::TEXT AS "cohortKey",
    c."label"::TEXT AS "cohortLabel",
    c."startDate"::DATE AS "startDate",
    c."endDate"::DATE AS "endDate",
    {{ toHcmTimestamptz('c."updatedAt"') }} AS "updatedAt"
FROM {{ source('pmkDwRaw', 'complianceCohortConfig') }} AS c
WHERE c."cohortKey" IS NOT NULL
