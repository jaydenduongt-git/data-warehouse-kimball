SELECT
    s."invoiceId"::BIGINT AS "invoiceId",
    SUM(COALESCE(s."price", s."surValue", 0))::NUMERIC(18, 2) AS "totalSurcharge"
FROM {{ source('pmkDwRaw', 'invoiceOrderSurcharges') }} AS s
WHERE s."invoiceId" IS NOT NULL
GROUP BY s."invoiceId"
