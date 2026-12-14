SELECT
    cg."id"::BIGINT AS "customerGroupId",
    cg."name"::TEXT AS "customerGroupName",
    cg."description"::TEXT AS "description",
    cg."retailerId"::BIGINT AS "retailerId",
    {{ toHcmTimestamptz('COALESCE(cg."updatedDate", cg."createdDate")') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'customerGroups') }} AS cg
WHERE cg."id" IS NOT NULL
