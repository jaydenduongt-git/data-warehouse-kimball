SELECT
    b."branchId"::INTEGER AS "branchId",
    b."branchName"::TEXT AS "branchName"
FROM {{ source('pmkDwRaw', 'branch') }} AS b
WHERE b."branchId" IS NOT NULL
