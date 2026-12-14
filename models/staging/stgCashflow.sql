SELECT
    cf."id"::BIGINT AS "cashflowId",
    cf."code"::TEXT AS "cashflowCode",
    {{ toHcmTimestamptz('cf."transDate"') }} AS "transDate",
    {{ toDateKey('cf."transDate"') }} AS "transDateKey",
    cf."branchId"::INTEGER AS "branchId",
    cf."userId"::BIGINT AS "userId",
    cf."partnerType"::TEXT AS "partnerType",
    cf."partnerId"::BIGINT AS "partnerId",
    cf."partnerName"::TEXT AS "partnerName",
    cf."cashFlowGroupId"::BIGINT AS "cashFlowGroupId",
    cf."cashGroup"::TEXT AS "cashGroup",
    cf."origin"::TEXT AS "origin",
    cf."method"::TEXT AS "paymentMethod",
    COALESCE(cf."amount", 0)::NUMERIC(18, 2) AS "amountVnd",
    cf."status"::INTEGER AS "statusCode",
    cf."statusValue"::TEXT AS "statusLabel",
    COALESCE(cf."usedForFinancialReporting", TRUE) AS "usedForFinancialReporting",
    {{ toHcmTimestamptz('cf."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'cashflow') }} AS cf
WHERE cf."id" IS NOT NULL
