WITH "apiCustomers" AS (
    SELECT
        'kiotvietApi'::TEXT AS "sourceSystem",
        c."customerId"::TEXT AS "sourceCustomerId",
        COALESCE(NULLIF(TRIM(c."code"), ''), 'KV-' || c."customerId"::TEXT) AS "customerCode",
        c."skCustomer"::BIGINT AS "sourceVersionId",
        c."name"::TEXT AS "customerName",
        c."customerGroupName"::TEXT AS "customerGroupName",
        c."customerTypeValue"::TEXT AS "customerType",
        c."organization"::TEXT AS "organization",
        c."gender" AS "gender",
        CASE
            WHEN c."birthDate" IS NULL THEN NULL
            WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, c."birthDate"::DATE)) < 25 THEN '<25'
            WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, c."birthDate"::DATE)) BETWEEN 25 AND 34 THEN '25-34'
            WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, c."birthDate"::DATE)) BETWEEN 35 AND 44 THEN '35-44'
            WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, c."birthDate"::DATE)) BETWEEN 45 AND 54 THEN '45-54'
            ELSE '55+'
        END AS "ageBand",
        c."locationName"::TEXT AS "locationName",
        c."wardName"::TEXT AS "wardName",
        NULLIF(TRIM(c."googleMapLink"), '')::TEXT AS "googleMapLink",
        COALESCE(
            SUBSTRING(c."googleMapLink" FROM '!3d(-?\d+\.\d+)!4d-?\d+\.\d+'),
            SUBSTRING(c."googleMapLink" FROM '[?&](?:query|q)=(-?\d+\.\d+),-?\d+\.\d+'),
            SUBSTRING(c."googleMapLink" FROM '@(-?\d+\.\d+),-?\d+\.\d+')
        )::NUMERIC(10, 7) AS "lat",
        COALESCE(
            SUBSTRING(c."googleMapLink" FROM '!3d-?\d+\.\d+!4d(-?\d+\.\d+)'),
            SUBSTRING(c."googleMapLink" FROM '[?&](?:query|q)=-?\d+\.\d+,(-?\d+\.\d+)'),
            SUBSTRING(c."googleMapLink" FROM '@-?\d+\.\d+,(-?\d+\.\d+)')
        )::NUMERIC(10, 7) AS "lon",
        c."customerCreatedBy"::TEXT AS "customerCreatedBy",
        {{ toHcmTimestamptz('c."customerCreatedDate"') }} AS "customerCreatedDate",
        {{ toHcmTimestamptz('c."customerModifiedDate"') }} AS "customerModifiedDate",
        {{ maskTail('c."contactNumber"') }} AS "maskedPhone",
        {{ maskTail('c."email"') }} AS "maskedEmail",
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
        {{ toHcmTimestamptz('c."lastTransactionDate"') }} AS "lastTransactionDate",
        {{ toHcmTimestamptz('c."validFrom"') }} AS "validFrom",
        {{ toHcmTimestamptz('c."validTo"') }} AS "validTo",
        COALESCE(c."isCurrent", TRUE) AS "isCurrent",
        {{ toHcmTimestamptz('c."updatedDate"') }} AS "updatedDate",
        ROW_NUMBER() OVER (
            PARTITION BY c."customerId"
            ORDER BY COALESCE(c."isCurrent", FALSE) DESC, c."updatedDate" DESC NULLS LAST, c."skCustomer" DESC NULLS LAST
        ) AS "rn"
    FROM {{ source('pmkDwRaw', 'customers') }} AS c
    WHERE c."customerId" IS NOT NULL
),

"dedupApiCustomers" AS (
    SELECT
        "sourceSystem",
        "sourceCustomerId",
        "customerCode",
        "sourceVersionId",
        "customerName",
        "customerGroupName",
        "customerType",
        "organization",
        "gender",
        "ageBand",
        "locationName",
        "wardName",
        "googleMapLink",
        CASE WHEN "lat" BETWEEN -90 AND 90 THEN "lat" ELSE NULL END AS "lat",
        CASE WHEN "lon" BETWEEN -180 AND 180 THEN "lon" ELSE NULL END AS "lon",
        "customerCreatedBy",
        "customerCreatedDate",
        "customerModifiedDate",
        "maskedPhone",
        "maskedEmail",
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
        "lastTransactionDate",
        "validFrom",
        "validTo",
        "isCurrent",
        "updatedDate"
    FROM "apiCustomers"
    WHERE "rn" = 1
),

"importCustomers" AS (
    SELECT
        'kiotvietImport'::TEXT AS "sourceSystem",
        NULLIF(TRIM(ci."Mã khách hàng"), '')::TEXT AS "sourceCustomerId",
        NULLIF(TRIM(ci."Mã khách hàng"), '')::TEXT AS "customerCode",
        NULL::BIGINT AS "sourceVersionId",
        ci."Tên khách hàng"::TEXT AS "customerName",
        ci."Nhóm khách hàng"::TEXT AS "customerGroupName",
        ci."Loại khách"::TEXT AS "customerType",
        ci."Tên công ty (xuất HĐ)"::TEXT AS "organization",
        CASE
            WHEN LOWER(TRIM(COALESCE(ci."Giới tính", ''))) IN ('nam', 'male', 'true', '1') THEN TRUE
            WHEN LOWER(TRIM(COALESCE(ci."Giới tính", ''))) IN ('nữ', 'nu', 'female', 'false', '0') THEN FALSE
            ELSE NULL
        END AS "gender",
        NULL::TEXT AS "ageBand",
        ci."Khu vực giao hàng"::TEXT AS "locationName",
        ci."Phường/Xã"::TEXT AS "wardName",
        NULL::TEXT AS "googleMapLink",
        NULL::NUMERIC(10, 7) AS "lat",
        NULL::NUMERIC(10, 7) AS "lon",
        ci."Người tạo"::TEXT AS "customerCreatedBy",
        {{ toHcmTimestamptz('NULLIF(TRIM(ci."Ngày tạo"), \'\')::TIMESTAMP') }} AS "customerCreatedDate",
        NULL::TIMESTAMPTZ AS "customerModifiedDate",
        {{ maskTail('ci."Điện thoại"') }} AS "maskedPhone",
        {{ maskTail('ci."Email"') }} AS "maskedEmail",
        {{ maskTail('ci."MST (xuất HĐ)"') }} AS "maskedTaxCode",
        {{ maskTail('ci."Số CCCD/CMND (xuất HĐ)"') }} AS "maskedNationalId",
        NULL::INTEGER AS "branchId",
        COALESCE(ci."Nợ cần thu hiện tại", 0)::NUMERIC(18, 2) AS "debtVnd",
        GREATEST(COALESCE(ci."Nợ cần thu hiện tại", 0), 0)::NUMERIC(18, 2) AS "customerOwedVnd",
        ABS(LEAST(COALESCE(ci."Nợ cần thu hiện tại", 0), 0))::NUMERIC(18, 2) AS "advancePaymentVnd",
        COALESCE(ci."Số ngày nợ", 0)::INTEGER AS "debtDays",
        COALESCE(ci."Tổng bán", 0)::NUMERIC(18, 2) AS "totalInvoicedVnd",
        COALESCE(ci."Tổng bán trừ trả hàng", 0)::NUMERIC(18, 2) AS "totalRevenueVnd",
        COALESCE(ci."Điểm hiện tại", 0)::NUMERIC(18, 2) AS "rewardPoint",
        COALESCE(ci."Tổng điểm", 0)::NUMERIC(18, 2) AS "totalPoint",
        {{ toHcmTimestamptz('NULLIF(TRIM(ci."Ngày giao dịch cuối"), \'\')::TIMESTAMP') }} AS "lastTransactionDate",
        {{ toHcmTimestamptz('ci."Ngày tải file"') }} AS "validFrom",
        NULL::TIMESTAMPTZ AS "validTo",
        TRUE AS "isCurrent",
        {{ toHcmTimestamptz('ci."Ngày tải file"') }} AS "updatedDate"
    FROM {{ source('pmkDwRaw', 'customers_imports') }} AS ci
    WHERE NULLIF(TRIM(ci."Mã khách hàng"), '') IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM "dedupApiCustomers" AS a
          WHERE a."customerCode" = NULLIF(TRIM(ci."Mã khách hàng"), '')
      )
)

SELECT * FROM "dedupApiCustomers"
UNION ALL
SELECT * FROM "importCustomers"
