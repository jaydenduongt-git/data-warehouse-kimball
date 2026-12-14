WITH "invoiceStats" AS (
    SELECT
        "customerCode",
        MIN(CASE WHEN "statusCode" <> 2 THEN "eventAt" END) AS "firstInvoiceAt",
        SUM(CASE WHEN "statusCode" <> 2 THEN 1 ELSE 0 END) AS "validInvoiceCount",
        SUM(CASE WHEN "statusCode" = 2 THEN 1 ELSE 0 END) AS "nonValidInvoiceCount"
    FROM {{ ref('stgInvoices') }}
    GROUP BY "customerCode"
),

"baseCustomers" AS (
    SELECT
        MD5(c."customerCode") AS "customerSk",
        c."sourceSystem",
        c."sourceCustomerId",
        c."customerCode",
        c."customerName",
        c."customerGroupName",
        c."customerType",
        c."customerCreatedBy",
        c."customerCreatedAt",
        c."customerModifiedAt",
        c."maskedPhone",
        c."maskedTaxCode",
        c."maskedNationalId",
        c."branchId",
        c."debtVnd",
        c."customerOwedVnd",
        c."advancePaymentVnd",
        c."debtDays",
        c."totalInvoicedVnd",
        c."totalRevenueVnd",
        c."rewardPoint",
        c."totalPoint",
        c."lastTransactionAt",
        inv."firstInvoiceAt",
        COALESCE(inv."validInvoiceCount", 0) AS "validInvoiceCount",
        COALESCE(inv."nonValidInvoiceCount", 0) AS "nonValidInvoiceCount",
        c."isCurrent",
        c."updatedAt",
        CURRENT_TIMESTAMP AS "loadedAt"
    FROM {{ ref('stgCustomers') }} AS c
    LEFT JOIN "invoiceStats" AS inv
        ON inv."customerCode" = c."customerCode"
),

"walkinFallback" AS (
    SELECT
        MD5('WALKIN') AS "customerSk",
        'system' AS "sourceSystem",
        'WALKIN' AS "sourceCustomerId",
        'WALKIN' AS "customerCode",
        'Walk-in Customer' AS "customerName",
        'Unassigned' AS "customerGroupName",
        CAST(NULL AS VARCHAR) AS "customerType",
        CAST(NULL AS VARCHAR) AS "customerCreatedBy",
        CAST(NULL AS TIMESTAMPTZ) AS "customerCreatedAt",
        CAST(NULL AS TIMESTAMPTZ) AS "customerModifiedAt",
        CAST(NULL AS VARCHAR) AS "maskedPhone",
        CAST(NULL AS VARCHAR) AS "maskedTaxCode",
        CAST(NULL AS VARCHAR) AS "maskedNationalId",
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
        inv."firstInvoiceAt",
        COALESCE(inv."validInvoiceCount", 0) AS "validInvoiceCount",
        COALESCE(inv."nonValidInvoiceCount", 0) AS "nonValidInvoiceCount",
        TRUE AS "isCurrent",
        CURRENT_TIMESTAMP AS "updatedAt",
        CURRENT_TIMESTAMP AS "loadedAt"
    FROM (SELECT 1) AS dummy
    LEFT JOIN "invoiceStats" AS inv
        ON inv."customerCode" = 'WALKIN'
    WHERE NOT EXISTS (
        SELECT 1 FROM "baseCustomers" AS b WHERE b."customerCode" = 'WALKIN'
    )
),

"unknownFallback" AS (
    SELECT
        MD5('-1') AS "customerSk",
        'system' AS "sourceSystem",
        '-1' AS "sourceCustomerId",
        'UNKNOWN' AS "customerCode",
        'Unknown Customer' AS "customerName",
        'Unassigned' AS "customerGroupName",
        CAST(NULL AS VARCHAR) AS "customerType",
        CAST(NULL AS VARCHAR) AS "customerCreatedBy",
        CAST(NULL AS TIMESTAMPTZ) AS "customerCreatedAt",
        CAST(NULL AS TIMESTAMPTZ) AS "customerModifiedAt",
        CAST(NULL AS VARCHAR) AS "maskedPhone",
        CAST(NULL AS VARCHAR) AS "maskedTaxCode",
        CAST(NULL AS VARCHAR) AS "maskedNationalId",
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
        CAST(NULL AS TIMESTAMPTZ) AS "firstInvoiceAt",
        CAST(0 AS BIGINT) AS "validInvoiceCount",
        CAST(0 AS BIGINT) AS "nonValidInvoiceCount",
        TRUE AS "isCurrent",
        CURRENT_TIMESTAMP AS "updatedAt",
        CURRENT_TIMESTAMP AS "loadedAt"
    WHERE NOT EXISTS (
        SELECT 1 FROM "baseCustomers" AS b WHERE b."customerCode" = 'UNKNOWN'
    )
)

SELECT * FROM "baseCustomers"
UNION ALL
SELECT * FROM "walkinFallback"
UNION ALL
SELECT * FROM "unknownFallback"
