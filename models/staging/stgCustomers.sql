WITH "apiCustomers" AS (
    SELECT
        'kiotvietApi'::TEXT AS "sourceSystem",
        c."customerId"::TEXT AS "sourceCustomerId",
        COALESCE(NULLIF(TRIM(c."code"), ''), 'KV-' || c."customerId"::TEXT) AS "customerCode",
        c."name"::TEXT AS "customerName",
        c."customerGroupName"::TEXT AS "customerGroupName",
        c."customerTypeValue"::TEXT AS "customerType",
        c."customerCreatedBy"::TEXT AS "customerCreatedBy",
        {{ toHcmTimestamptz('c."customerCreatedDate"') }} AS "customerCreatedAt",
        {{ toHcmTimestamptz('c."customerModifiedDate"') }} AS "customerModifiedAt",
        {{ maskTail('c."contactNumber"') }} AS "maskedPhone",
        {{ maskTail('c."taxCode"') }} AS "maskedTaxCode",
        {{ maskTail('c."identificationNumber"') }} AS "maskedNationalId",
        c."branchId"::INTEGER AS "branchId",
        COALESCE(c."debt", 0)::NUMERIC(18, 2) AS "debtVnd",
        GREATEST(COALESCE(c."debt", 0), 0)::NUMERIC(18, 2) AS "customerOwedVnd",
        ABS(LEAST(COALESCE(c."debt", 0), 0))::NUMERIC(18, 2) AS "advancePaymentVnd",
        COALESCE(c."debtDays", 0)::INTEGER AS "debtDays",
        COALESCE(c."totalInvoiced", 0)::NUMERIC(18, 2) AS "totalInvoicedVnd",
        COALESCE(c."totalRevenue", 0)::NUMERIC(18, 2) AS "totalRevenueVnd",
        COALESCE(c."rewardPoint", 0)::NUMERIC(18, 2) AS "rewardPoint",
        COALESCE(c."totalPoint", 0)::NUMERIC(18, 2) AS "totalPoint",
        {{ toHcmTimestamptz('c."lastTransactionDate"') }} AS "lastTransactionAt",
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
        "customerType",
        "customerCreatedBy",
        "customerCreatedAt",
        "customerModifiedAt",
        "maskedPhone",
        "maskedTaxCode",
        "maskedNationalId",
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
        ci."Loại khách"::TEXT AS "customerType",
        ci."Người tạo"::TEXT AS "customerCreatedBy",
        NULL::TIMESTAMPTZ AS "customerCreatedAt",
        NULL::TIMESTAMPTZ AS "customerModifiedAt",
        {{ maskTail('ci."Điện thoại"') }} AS "maskedPhone",
        {{ maskTail('ci."MST (xuất HĐ)"') }} AS "maskedTaxCode",
        {{ maskTail('ci."Số CCCD/CMND (xuất HĐ)"') }} AS "maskedNationalId",
        NULL::INTEGER AS "branchId",
        0::NUMERIC(18, 2) AS "debtVnd",
        0::NUMERIC(18, 2) AS "customerOwedVnd",
        0::NUMERIC(18, 2) AS "advancePaymentVnd",
        0::INTEGER AS "debtDays",
        0::NUMERIC(18, 2) AS "totalInvoicedVnd",
        0::NUMERIC(18, 2) AS "totalRevenueVnd",
        0::NUMERIC(18, 2) AS "rewardPoint",
        0::NUMERIC(18, 2) AS "totalPoint",
        NULL::TIMESTAMPTZ AS "lastTransactionAt",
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
    "customerType",
    "customerCreatedBy",
    "customerCreatedAt",
    "customerModifiedAt",
    "maskedPhone",
    "maskedTaxCode",
    "maskedNationalId",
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
    "updatedAt"
FROM "dedupApiCustomers"
UNION ALL
SELECT
    "sourceSystem",
    "sourceCustomerId",
    "customerCode",
    "customerName",
    "customerGroupName",
    "customerType",
    "customerCreatedBy",
    "customerCreatedAt",
    "customerModifiedAt",
    "maskedPhone",
    "maskedTaxCode",
    "maskedNationalId",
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
    "updatedAt"
FROM "importCustomers"
