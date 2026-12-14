SELECT
    cgd."id"::BIGINT AS "groupDetailId",
    cgd."groupId"::BIGINT AS "customerGroupId",
    cgd."customerId"::BIGINT AS "customerId",
    cgd."memberType"::INTEGER AS "memberType",
    cgd."retailerId"::BIGINT AS "retailerId",
    {{ toHcmTimestamptz('cgd."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'customerGroupDetails') }} AS cgd
WHERE cgd."groupId" IS NOT NULL
  AND cgd."customerId" IS NOT NULL
