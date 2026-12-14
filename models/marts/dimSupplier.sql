WITH "combinedSuppliers" AS (
    SELECT
        "supplierCode",
        "supplierName",
        "supplierId",
        "updatedAt"
    FROM {{ ref('stgPurchaseOrders') }}
    WHERE "supplierCode" IS NOT NULL

    UNION ALL

    SELECT
        "supplierCode",
        "supplierName",
        CAST(NULL AS BIGINT) AS "supplierId",
        "updatedAt"
    FROM {{ ref('stgSupplierReturns') }}
    WHERE "supplierCode" IS NOT NULL
),

"ranked" AS (
    SELECT
        "supplierCode",
        "supplierName",
        "supplierId",
        "updatedAt",
        ROW_NUMBER() OVER (
            PARTITION BY "supplierCode"
            ORDER BY "supplierId" DESC NULLS LAST, "updatedAt" DESC NULLS LAST
        ) AS "rn"
    FROM "combinedSuppliers"
)

SELECT
    MD5("supplierCode") AS "supplierSk",
    "supplierCode",
    COALESCE(NULLIF(TRIM("supplierName"), ''), "supplierCode") AS "supplierName",
    "supplierId",
    "updatedAt",
    CURRENT_TIMESTAMP AS "loadedAt"
FROM "ranked"
WHERE "rn" = 1

UNION ALL

SELECT
    MD5('-1') AS "supplierSk",
    'UNKNOWN' AS "supplierCode",
    'Unknown Supplier' AS "supplierName",
    CAST(NULL AS BIGINT) AS "supplierId",
    CAST(NULL AS TIMESTAMPTZ) AS "updatedAt",
    CURRENT_TIMESTAMP AS "loadedAt"
WHERE NOT EXISTS (
    SELECT 1 FROM "ranked" WHERE "supplierCode" = 'UNKNOWN'
)
