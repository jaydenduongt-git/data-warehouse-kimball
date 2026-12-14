SELECT
    r."id"::BIGINT AS "returnId",
    r."code"::TEXT AS "returnCode",
    r."invoiceId"::BIGINT AS "invoiceId",
    r."branchId"::INTEGER AS "branchId",
    r."receivedById"::BIGINT AS "receivedByUserId",
    r."customerId"::BIGINT AS "customerId",
    COALESCE(NULLIF(TRIM(r."customerCode"), ''), 'WALKIN') AS "customerCode",
    COALESCE(r."returnTotal", 0)::NUMERIC(18, 2) AS "returnTotal",
    COALESCE(r."returnDiscount", 0)::NUMERIC(18, 2) AS "returnDiscount",
    COALESCE(r."returnFee", 0)::NUMERIC(18, 2) AS "returnFee",
    COALESCE(r."status", 0)::INTEGER AS "statusCode",
    {{ toHcmTimestamptz('r."returnDate"') }} AS "eventDate",
    {{ toHcmTimestamptz('r."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'returns') }} AS r
WHERE r."id" IS NOT NULL
