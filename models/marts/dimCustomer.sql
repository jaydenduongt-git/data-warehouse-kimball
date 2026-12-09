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
        NULL::INTEGER AS "branchId",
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
