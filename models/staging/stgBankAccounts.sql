SELECT
    ba."id"::BIGINT AS "bankAccountId",
    ba."bankName"::TEXT AS "bankName",
    CASE
        WHEN NULLIF(TRIM(ba."accountNumber"), '') IS NOT NULL
        THEN '***' || RIGHT(TRIM(ba."accountNumber"), 4)
        ELSE NULL
    END AS "maskedAccountNumber",
    ba."accountType"::TEXT AS "accountType",
    ba."description"::TEXT AS "description",
    ba."retailerId"::BIGINT AS "retailerId",
    {{ toHcmTimestamptz('COALESCE(ba."modifiedDate", ba."updatedDate", ba."createdDate")') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'bankAccounts') }} AS ba
WHERE ba."id" IS NOT NULL
