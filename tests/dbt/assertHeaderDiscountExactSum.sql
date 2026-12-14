WITH "lineSums" AS (
    SELECT
        "invoiceId",
        SUM("allocatedDiscountAmount") AS "sumAllocatedDiscount"
    FROM {{ ref('factSalesLines') }}
    GROUP BY "invoiceId"
)

SELECT
    i."invoiceId",
    i."headerDiscount",
    l."sumAllocatedDiscount"
FROM {{ ref('stgInvoices') }} AS i
INNER JOIN "lineSums" AS l
    ON i."invoiceId" = l."invoiceId"
WHERE
    ABS(i."headerDiscount" - l."sumAllocatedDiscount") > 0.01
    AND EXISTS (
        SELECT 1
        FROM {{ ref('factSalesLines') }} AS f
        WHERE
            f."invoiceId" = i."invoiceId"
            AND f."grossAmount" > 0
    )
