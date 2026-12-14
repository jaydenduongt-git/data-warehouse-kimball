WITH "dedup" AS (
    SELECT
        sr.*,
        ROW_NUMBER() OVER (
            PARTITION BY sr."Mã trả hàng nhập", sr."Mã hàng", COALESCE(sr."Số lượng", 0), COALESCE(sr."Thành tiền", 0)
            ORDER BY sr."updatedDate" DESC NULLS LAST, sr."Ngày tải file" DESC NULLS LAST
        ) AS "rn"
    FROM {{ source('pmkDwRaw', 'tra_hang_ncc_imports') }} AS sr
    WHERE sr."Mã trả hàng nhập" IS NOT NULL
      AND sr."Mã hàng" IS NOT NULL
)

SELECT
    sr."Thời gian"::DATE AS "returnCalendarDate",
    (TO_CHAR(sr."Thời gian", 'YYYYMMDD'))::INTEGER AS "returnDateKey",
    {{ toHcmTimestamptz('sr."Thời gian"') }} AS "returnDate",
    TRIM(sr."Chi nhánh")::TEXT AS "branchName",
    TRIM(sr."Mã trả hàng nhập")::TEXT AS "returnCode",
    TRIM(sr."Mã nhà cung cấp")::TEXT AS "supplierCode",
    TRIM(sr."Tên nhà cung cấp")::TEXT AS "supplierName",
    TRIM(sr."Người trả")::TEXT AS "returnedBy",
    TRIM(sr."Người tạo")::TEXT AS "createdBy",
    sr."Ghi chú"::TEXT AS "notes",
    COALESCE(sr."Tổng tiền hàng trả", 0)::NUMERIC(18, 2) AS "grossReturnAmountVnd",
    COALESCE(sr."Giảm giá", 0)::NUMERIC(18, 2) AS "headerDiscountAmountVnd",
    COALESCE(sr."NCC cần trả", 0)::NUMERIC(18, 2) AS "supplierPayableAmountVnd",
    TRIM(sr."Mã hàng")::TEXT AS "productCode",
    COALESCE(sr."Số lượng", 0)::NUMERIC(18, 4) AS "quantity",
    COALESCE(sr."Giá trả lại", 0)::NUMERIC(18, 2) AS "returnPriceVnd",
    COALESCE(sr."Giảm giá trả lại", 0)::NUMERIC(18, 2) AS "lineDiscountVnd",
    COALESCE(sr."Giảm giá trả lại (%)", 0)::NUMERIC(8, 4) AS "lineDiscountPct",
    COALESCE(sr."Thành tiền", 0)::NUMERIC(18, 2) AS "lineTotalVnd",
    UPPER(TRIM(sr."Trạng thái"))::TEXT AS "statusLabel",
    sr."Trạng thái"::TEXT AS "statusRaw",
    {{ toHcmTimestamptz('COALESCE(sr."updatedDate", sr."Ngày tải file")') }} AS "updatedDate"
FROM "dedup" AS sr
WHERE sr."rn" = 1
