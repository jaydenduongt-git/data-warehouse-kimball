WITH "baseCustomers" AS (
    SELECT
        MD5("customerCode") AS "customerSk",
        "sourceSystem",
        "sourceCustomerId",
        "customerCode",
        "customerName",
        "customerGroupName",
        "contactNumber",
        "taxCode",
        "branchId",
        "debtVnd",
        "customerOwedVnd",
        "advancePaymentVnd",
        "debtDays",
        "totalInvoicedVnd",
        "totalRevenueVnd",
        "rewardPoint",
        "totalPoint",
        "lastTransactionAt",
        "isCurrent",
        "updatedAt",
        CURRENT_TIMESTAMP AS "loadedAt"
    FROM {{ ref('stgCustomers') }}
),

"walkinFallback" AS (
    SELECT
        MD5('WALKIN') AS "customerSk",
        'system'::TEXT AS "sourceSystem",
        'WALKIN'::TEXT AS "sourceCustomerId",
        'WALKIN'::TEXT AS "customerCode",
        'Walk-in Customer'::TEXT AS "customerName",
        'Unassigned'::TEXT AS "customerGroupName",
        NULL::TEXT AS "contactNumber",
        NULL::TEXT AS "taxCode",
        CAST(NULL AS INTEGER) AS "branchId",
        CAST(0 AS NUMERIC(18, 2)) AS "debtVnd",
        CAST(0 AS NUMERIC(18, 2)) AS "customerOwedVnd",
        CAST(0 AS NUMERIC(18, 2)) AS "advancePaymentVnd",
        CAST(0 AS INTEGER) AS "debtDays",
        CAST(0 AS NUMERIC(18, 2)) AS "totalInvoicedVnd",
        CAST(0 AS NUMERIC(18, 2)) AS "totalRevenueVnd",
        CAST(0 AS NUMERIC(18, 2)) AS "rewardPoint",
        CAST(0 AS NUMERIC(18, 2)) AS "totalPoint",
        CAST(NULL AS TIMESTAMPTZ) AS "lastTransactionAt",
        TRUE AS "isCurrent",
        CURRENT_TIMESTAMP AS "updatedAt",
        CURRENT_TIMESTAMP AS "loadedAt"
    WHERE NOT EXISTS (
        SELECT 1 FROM "baseCustomers" AS b WHERE b."customerCode" = 'WALKIN'
    )
)

SELECT * FROM "baseCustomers"
UNION ALL
SELECT * FROM "walkinFallback"
