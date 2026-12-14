SELECT
    ip."id"::BIGINT AS "paymentId",
    ip."invoiceId"::BIGINT AS "invoiceId",
    ip."code"::TEXT AS "paymentCode",
    COALESCE(ip."amount", 0)::NUMERIC(18, 2) AS "amountVnd",
    ip."method"::TEXT AS "paymentMethod",
    ip."status"::INTEGER AS "statusCode",
    ip."statusValue"::TEXT AS "statusLabel",
    {{ toHcmTimestamptz('ip."transDate"') }} AS "transDate",
    {{ toDateKey('ip."transDate"') }} AS "transDateKey",
    ip."accountId"::BIGINT AS "bankAccountId",
    {{ toHcmTimestamptz('COALESCE(ip."updatedDate", ip."createdDate")') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'invoicePayments') }} AS ip
WHERE ip."id" IS NOT NULL
  AND ip."invoiceId" IS NOT NULL
