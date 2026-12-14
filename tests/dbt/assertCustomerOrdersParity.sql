WITH "apiOrders" AS (
    SELECT
        "invoiceId",
        "netSalesVnd"
    FROM {{ ref('factCustomerOrders') }}
    WHERE
        "sourceSystem" = 'kiotvietApi'
        AND "statusCode" = 1
        AND "hasLineItems" = TRUE
),

"rawInvoices" AS (
    SELECT
        "invoiceId",
        "invoiceTotal"
    FROM {{ ref('stgInvoices') }}
    WHERE
        "sourceSystem" = 'kiotvietApi'
        AND "statusCode" = 1
)

SELECT
    o."netSalesVnd",
    i."invoiceTotal",
    COALESCE(o."invoiceId", i."invoiceId") AS "invoiceId"
FROM "apiOrders" AS o
FULL OUTER JOIN "rawInvoices" AS i
    ON o."invoiceId" = i."invoiceId"
WHERE
    o."invoiceId" IS NULL
    OR i."invoiceId" IS NULL
    OR ABS(o."netSalesVnd" - i."invoiceTotal") > 0.01
