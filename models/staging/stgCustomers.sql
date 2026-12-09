WITH "apiCustomers" AS (
    SELECT
        'kiotvietApi'::TEXT AS "sourceSystem",
        c."customerId"::TEXT AS "sourceCustomerId",
        COALESCE(NULLIF(TRIM(c."code"), ''), 'KV-' || c."customerId"::TEXT) AS "customerCode",
        c."name"::TEXT AS "customerName",
        c."customerGroupName"::TEXT AS "customerGroupName",
        c."contactNumber"::TEXT AS "contactNumber",
        c."taxCode"::TEXT AS "taxCode",
        c."branchId"::INTEGER AS "branchId",
        COALESCE(c."isCurrent", TRUE) AS "isCurrent",
        {{ toHcmTimestamptz('c."updatedDate"') }} AS "updatedAt",
        ROW_NUMBER() OVER (
            PARTITION BY c."customerId"
            ORDER BY COALESCE(c."isCurrent", FALSE) DESC, c."updatedDate" DESC NULLS LAST
        ) AS "rn"
    FROM {{ source('pmkDwRaw', 'customers') }} AS c
    WHERE c."customerId" IS NOT NULL
),

"dedupApiCustomers" AS (
    SELECT
        "sourceSystem",
        "sourceCustomerId",
        "customerCode",
        "customerName",
        "customerGroupName",
        "contactNumber",
        "taxCode",
        "branchId",
        "isCurrent",
        "updatedAt"
    FROM "apiCustomers"
    WHERE "rn" = 1
),

"importCustomers" AS (
    SELECT
        'kiotvietImport'::TEXT AS "sourceSystem",
        NULLIF(TRIM(ci."Mã khách hàng"), '')::TEXT AS "sourceCustomerId",
        NULLIF(TRIM(ci."Mã khách hàng"), '')::TEXT AS "customerCode",
        ci."Tên khách hàng"::TEXT AS "customerName",
        ci."Nhóm khách hàng"::TEXT AS "customerGroupName",
        ci."Điện thoại"::TEXT AS "contactNumber",
        ci."MST (xuất HĐ)"::TEXT AS "taxCode",
        NULL::INTEGER AS "branchId",
        TRUE AS "isCurrent",
        {{ toHcmTimestamptz('ci."Ngày tải file"') }} AS "updatedAt"
    FROM {{ source('pmkDwRaw', 'customers_imports') }} AS ci
    WHERE NULLIF(TRIM(ci."Mã khách hàng"), '') IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM "dedupApiCustomers" AS a
          WHERE a."customerCode" = NULLIF(TRIM(ci."Mã khách hàng"), '')
      )
)

SELECT
    "sourceSystem",
    "sourceCustomerId",
    "customerCode",
    "customerName",
    "customerGroupName",
    "contactNumber",
    "taxCode",
    "branchId",
    "isCurrent",
    "updatedAt"
FROM "dedupApiCustomers"
UNION ALL
SELECT
    "sourceSystem",
    "sourceCustomerId",
    "customerCode",
    "customerName",
    "customerGroupName",
    "contactNumber",
    "taxCode",
    "branchId",
    "isCurrent",
    "updatedAt"
FROM "importCustomers"
