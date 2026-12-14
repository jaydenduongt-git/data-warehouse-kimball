SELECT
    t."id"::BIGINT AS "transferId",
    t."code"::TEXT AS "transferCode",
    t."status"::INTEGER AS "statusCode",
    {{ toHcmTimestamptz('t."transferredDate"') }} AS "transferredDate",
    {{ toDateKey('t."transferredDate"') }} AS "transferredDateKey",
    {{ toHcmTimestamptz('t."receivedDate"') }} AS "receivedDate",
    t."createdById"::BIGINT AS "createdByUserId",
    t."fromBranchId"::INTEGER AS "fromBranchId",
    t."toBranchId"::INTEGER AS "toBranchId",
    t."noteBySource"::TEXT AS "noteBySource",
    t."noteByDestination"::TEXT AS "noteByDestination",
    {{ toHcmTimestamptz('t."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'transfers') }} AS t
WHERE t."id" IS NOT NULL
