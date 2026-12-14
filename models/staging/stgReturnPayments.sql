SELECT
    rp."id"::BIGINT AS "paymentId",
    rp."returnId"::BIGINT AS "returnId",
    rp."code"::TEXT AS "paymentCode",
    COALESCE(rp."amount", 0)::NUMERIC(18, 2) AS "amountVnd",
    rp."method"::TEXT AS "paymentMethod",
    rp."status"::INTEGER AS "statusCode",
    rp."statusValue"::TEXT AS "statusLabel",
    {{ toHcmTimestamptz('rp."transDate"') }} AS "transDate",
    {{ toDateKey('rp."transDate"') }} AS "transDateKey",
    rp."accountId"::BIGINT AS "bankAccountId",
    {{ toHcmTimestamptz('rp."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'returnPayments') }} AS rp
WHERE rp."id" IS NOT NULL
  AND rp."returnId" IS NOT NULL
