WITH "apiInvoices" AS (
    SELECT
        'kiotvietApi'::TEXT AS "sourceSystem",
        i."id"::BIGINT AS "invoiceId",
        i."code"::TEXT AS "invoiceCode",
        i."branchId"::INTEGER AS "branchId",
        i."soldById"::BIGINT AS "soldByUserId",
        i."customerId"::BIGINT AS "customerId",
        COALESCE(NULLIF(TRIM(i."customerCode"), ''), 'WALKIN') AS "customerCode",
        COALESCE(NULLIF(TRIM(i."saleChannelName"), ''), NULLIF(TRIM(i."saleChannel"->>'Name'), ''), 'Direct')::TEXT AS "saleChannelName",
        NULLIF(TRIM(i."priceList"), '')::TEXT AS "invoicePriceList",
        COALESCE(i."total", 0)::NUMERIC(18, 2) AS "invoiceTotal",
        COALESCE(i."totalPayment", 0)::NUMERIC(18, 2) AS "totalPayment",
        GREATEST(COALESCE(i."total", 0) - COALESCE(i."totalPayment", 0), 0)::NUMERIC(18, 2) AS "remainingOwedVnd",
        ABS(LEAST(COALESCE(i."total", 0) - COALESCE(i."totalPayment", 0), 0))::NUMERIC(18, 2) AS "advanceOverpaidVnd",
        COALESCE(i."discount", 0)::NUMERIC(18, 2) AS "headerDiscount",
        COALESCE(i."discountRatio", 0)::NUMERIC(10, 4) AS "discountRatio",
        i."description"::TEXT AS "description",
        COALESCE(i."status", 0)::INTEGER AS "statusCode",
        i."statusValue"::TEXT AS "statusValue",
        {{ toHcmTimestamptz('i."purchaseDate"') }} AS "eventDate",
        {{ toHcmTimestamptz('i."updatedDate"') }} AS "updatedDate"
    FROM {{ source('pmkDwRaw', 'invoices') }} AS i
    WHERE i."id" IS NOT NULL
),

"importInvoices" AS (
    SELECT DISTINCT ON (imp."Mã hóa đơn")
        'kiotvietImport'::TEXT AS "sourceSystem",
        -ABS(('x' || SUBSTR(MD5(imp."Mã hóa đơn"), 1, 15))::BIT(60)::BIGINT) AS "invoiceId",
        imp."Mã hóa đơn"::TEXT AS "invoiceCode",
        NULL::INTEGER AS "branchId",
        NULL::BIGINT AS "soldByUserId",
        NULL::BIGINT AS "customerId",
        COALESCE(NULLIF(TRIM(imp."Mã khách hàng"), ''), 'WALKIN') AS "customerCode",
        'Import'::TEXT AS "saleChannelName",
        NULL::TEXT AS "invoicePriceList",
        COALESCE(imp."Khách cần trả", 0)::NUMERIC(18, 2) AS "invoiceTotal",
        COALESCE(imp."Khách đã trả", 0)::NUMERIC(18, 2) AS "totalPayment",
        GREATEST(COALESCE(imp."Khách cần trả", 0) - COALESCE(imp."Khách đã trả", 0), 0)::NUMERIC(18, 2) AS "remainingOwedVnd",
        ABS(LEAST(COALESCE(imp."Khách cần trả", 0) - COALESCE(imp."Khách đã trả", 0), 0))::NUMERIC(18, 2) AS "advanceOverpaidVnd",
        COALESCE(imp."Giảm giá hóa đơn", 0)::NUMERIC(18, 2) AS "headerDiscount",
        0::NUMERIC(10, 4) AS "discountRatio",
        NULL::TEXT AS "description",
        CASE
            WHEN UPPER(TRIM(COALESCE(imp."Trạng thái", ''))) LIKE '%HỦY%' THEN 2
            ELSE 1
        END::INTEGER AS "statusCode",
        imp."Trạng thái"::TEXT AS "statusValue",
        {{ toHcmTimestamptz('imp."Thời gian"') }} AS "eventDate",
        {{ toHcmTimestamptz('imp."updatedDate"') }} AS "updatedDate"
    FROM {{ source('pmkDwRaw', 'invoices_imports') }} AS imp
    WHERE NULLIF(TRIM(imp."Mã hóa đơn"), '') IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM "apiInvoices" AS a
          WHERE a."invoiceCode" = imp."Mã hóa đơn"
      )
    ORDER BY imp."Mã hóa đơn", imp."updatedDate" DESC NULLS LAST
)

SELECT * FROM "apiInvoices"
UNION ALL
SELECT * FROM "importInvoices"
