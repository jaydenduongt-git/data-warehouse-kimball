WITH "invoiceStats" AS (
    SELECT
        "customerCode",
        MIN(CASE WHEN "statusCode" <> 2 THEN "eventDate" END) AS "firstInvoiceDate",
        SUM(CASE WHEN "statusCode" <> 2 THEN 1 ELSE 0 END) AS "validInvoiceCount",
        SUM(CASE WHEN "statusCode" = 2 THEN 1 ELSE 0 END) AS "nonValidInvoiceCount"
    FROM {{ ref('stgInvoices') }}
    GROUP BY "customerCode"
),

"baseCustomers" AS (
    SELECT
        MD5(c."customerCode") AS "customerSk",
        MD5(CONCAT(c."customerCode", '|', COALESCE(CAST(c."sourceVersionId" AS VARCHAR), '0'))) AS "customerVersionSk",
        c."sourceSystem",
        c."sourceCustomerId",
        c."customerCode",
        c."customerName",
        c."customerGroupName",
        c."customerType",
        c."organization",
        c."gender",
        c."ageBand",
        c."locationName",
        c."wardName",
        c."googleMapLink",
        c."lat",
        c."lon",
        c."customerCreatedBy",
        c."customerCreatedDate",
        c."customerModifiedDate",
        c."maskedPhone",
        c."maskedEmail",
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
        c."lastTransactionDate",
        inv."firstInvoiceDate",
        COALESCE(inv."validInvoiceCount", 0) AS "validInvoiceCount",
        COALESCE(inv."nonValidInvoiceCount", 0) AS "nonValidInvoiceCount",
        c."validFrom",
        c."validTo",
        c."isCurrent",
        c."updatedDate",
        CURRENT_TIMESTAMP AS "loadedDate"
    FROM {{ ref('stgCustomers') }} AS c
    LEFT JOIN "invoiceStats" AS inv
        ON inv."customerCode" = c."customerCode"
),

"walkinFallback" AS (
    SELECT
        MD5('WALKIN') AS "customerSk",
        MD5('WALKIN|0') AS "customerVersionSk",
        'system' AS "sourceSystem",
        'WALKIN' AS "sourceCustomerId",
        'WALKIN' AS "customerCode",
        'Walk-in Customer' AS "customerName",
        'Unassigned' AS "customerGroupName",
        CAST(NULL AS VARCHAR) AS "customerType",
        CAST(NULL AS VARCHAR) AS "organization",
        CAST(NULL AS BOOLEAN) AS "gender",
        CAST(NULL AS VARCHAR) AS "ageBand",
        CAST(NULL AS VARCHAR) AS "locationName",
        CAST(NULL AS VARCHAR) AS "wardName",
        CAST(NULL AS VARCHAR) AS "googleMapLink",
        CAST(NULL AS NUMERIC(10, 7)) AS "lat",
        CAST(NULL AS NUMERIC(10, 7)) AS "lon",
        CAST(NULL AS VARCHAR) AS "customerCreatedBy",
        CAST(NULL AS TIMESTAMPTZ) AS "customerCreatedDate",
        CAST(NULL AS TIMESTAMPTZ) AS "customerModifiedDate",
        CAST(NULL AS VARCHAR) AS "maskedPhone",
        CAST(NULL AS VARCHAR) AS "maskedEmail",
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
        CAST(NULL AS TIMESTAMPTZ) AS "lastTransactionDate",
        inv."firstInvoiceDate",
        COALESCE(inv."validInvoiceCount", 0) AS "validInvoiceCount",
        COALESCE(inv."nonValidInvoiceCount", 0) AS "nonValidInvoiceCount",
        CAST(NULL AS TIMESTAMPTZ) AS "validFrom",
        CAST(NULL AS TIMESTAMPTZ) AS "validTo",
        TRUE AS "isCurrent",
        CURRENT_TIMESTAMP AS "updatedDate",
        CURRENT_TIMESTAMP AS "loadedDate"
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
        MD5('-1|0') AS "customerVersionSk",
        'system' AS "sourceSystem",
        '-1' AS "sourceCustomerId",
        'UNKNOWN' AS "customerCode",
        'Unknown Customer' AS "customerName",
        'Unassigned' AS "customerGroupName",
        CAST(NULL AS VARCHAR) AS "customerType",
        CAST(NULL AS VARCHAR) AS "organization",
        CAST(NULL AS BOOLEAN) AS "gender",
        CAST(NULL AS VARCHAR) AS "ageBand",
        CAST(NULL AS VARCHAR) AS "locationName",
        CAST(NULL AS VARCHAR) AS "wardName",
        CAST(NULL AS VARCHAR) AS "googleMapLink",
        CAST(NULL AS NUMERIC(10, 7)) AS "lat",
        CAST(NULL AS NUMERIC(10, 7)) AS "lon",
        CAST(NULL AS VARCHAR) AS "customerCreatedBy",
        CAST(NULL AS TIMESTAMPTZ) AS "customerCreatedDate",
        CAST(NULL AS TIMESTAMPTZ) AS "customerModifiedDate",
        CAST(NULL AS VARCHAR) AS "maskedPhone",
        CAST(NULL AS VARCHAR) AS "maskedEmail",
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
        CAST(NULL AS TIMESTAMPTZ) AS "lastTransactionDate",
        CAST(NULL AS TIMESTAMPTZ) AS "firstInvoiceDate",
        CAST(0 AS BIGINT) AS "validInvoiceCount",
        CAST(0 AS BIGINT) AS "nonValidInvoiceCount",
        CAST(NULL AS TIMESTAMPTZ) AS "validFrom",
        CAST(NULL AS TIMESTAMPTZ) AS "validTo",
        TRUE AS "isCurrent",
        CURRENT_TIMESTAMP AS "updatedDate",
        CURRENT_TIMESTAMP AS "loadedDate"
    WHERE NOT EXISTS (
        SELECT 1 FROM "baseCustomers" AS b WHERE b."customerCode" = 'UNKNOWN'
    )
)

SELECT * FROM "baseCustomers"
UNION ALL
SELECT * FROM "walkinFallback"
UNION ALL
SELECT * FROM "unknownFallback"
