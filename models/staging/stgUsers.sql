SELECT
    u."id"::BIGINT AS "userId",
    NULLIF(TRIM(u."userName"), '')::TEXT AS "userName",
    COALESCE(NULLIF(TRIM(u."givenName"), ''), u."userName", 'User-' || u."id"::TEXT)::TEXT AS "displayName",
    u."retailerId"::INTEGER AS "retailerId",
    CASE
        WHEN NULLIF(TRIM(u."mobilePhone"), '') IS NOT NULL
        THEN '***' || RIGHT(TRIM(u."mobilePhone"), 4)
        ELSE NULL
    END AS "maskedPhone",
    {{ toHcmTimestamptz('COALESCE(u."updated_at", u."createdDate")') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'users') }} AS u
WHERE u."id" IS NOT NULL
