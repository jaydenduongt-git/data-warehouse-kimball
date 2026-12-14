SELECT
    a."Chi Nhánh"::TEXT AS "branchName",
    a."Mã KH"::TEXT AS "customerCode",
    a."Mã HD"::TEXT AS "invoiceCode",
    {{ toHcmTimestamptz('a."Ngày KH Mua Hàng"') }} AS "purchaseDate",
    {{ toDateKey('a."Ngày KH Mua Hàng"') }} AS "purchaseDateKey",
    a."Phân Nhóm Audit"::TEXT AS "auditGroup",
    a."Loại KH"::TEXT AS "customerType",
    a."Bảng Giá Mặc Định"::TEXT AS "defaultPriceBook",
    a."Bảng Giá Theo HD"::TEXT AS "invoicePriceBook",
    a."Kênh Bán Hàng Theo HD"::TEXT AS "invoiceSalesChannel",
    CASE
        WHEN NULLIF(TRIM(a."Mã Số Thuế"), '') IS NOT NULL
        THEN '***' || RIGHT(TRIM(a."Mã Số Thuế"), 4)
        ELSE NULL
    END AS "maskedTaxCode",
    CASE
        WHEN NULLIF(TRIM(a."CCCD"), '') IS NOT NULL
        THEN '***' || RIGHT(TRIM(a."CCCD"), 4)
        ELSE NULL
    END AS "maskedNationalId",
    a."Người Tạo Khách"::TEXT AS "customerCreatedBy",
    {{ toHcmTimestamptz('a."Ngày Tạo Khách"') }} AS "customerCreatedDate",
    {{ toHcmTimestamptz('a."Ngày Chỉnh Sửa"') }} AS "customerModifiedDate",
    a."Ghi Chú - MST"::TEXT AS "taxNote",
    a."MST sai chuẩn"::TEXT AS "invalidTaxNote",
    a."Bảng Giá Dùng Cao Nhất"::TEXT AS "topPriceBook",
    COALESCE(a."% Sử Dụng Cao Nhất", 0)::NUMERIC(8, 4) AS "topPriceBookPct",
    COALESCE(a."Số bảng giá đã dùng", 0)::BIGINT AS "distinctPriceBooksUsed",
    a."Chi Tiết Bảng Giá Đã Dùng"::TEXT AS "priceBookUsageDetail",
    COALESCE(a."% Dùng Bảng Giá Mặc Định", 0)::NUMERIC(8, 4) AS "defaultPriceBookPct",
    a."Kênh Bán Dùng Cao Nhất"::TEXT AS "topSalesChannel",
    COALESCE(a."% Sử Dụng Kênh Bán Cao Nhất", 0)::NUMERIC(8, 4) AS "topSalesChannelPct",
    a."Chi Tiết Kênh Bán Đã Dùng"::TEXT AS "salesChannelUsageDetail",
    {{ toHcmTimestamptz('a."refreshDate"') }} AS "refreshedDate"
FROM {{ source('pmkDwRaw', 'factCustomerComplianceAudit') }} AS a
