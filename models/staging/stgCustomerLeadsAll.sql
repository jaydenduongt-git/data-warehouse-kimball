SELECT
    ROW_NUMBER() OVER (
        ORDER BY l."ngày__tiếp_nhận" NULLS LAST, l."nguồn_lead", l."tên_lead", l."updateddate"
    ) AS "leadSeq",
    {{ toHcmTimestamptz('l."ngày__tiếp_nhận"') }} AS "receivedAt",
    {{ toDateKey('l."ngày__tiếp_nhận"') }} AS "receivedDateKey",
    NULLIF(TRIM(l."nguồn_lead"), '')::TEXT AS "leadSource",
    NULLIF(TRIM(l."tên_lead"), '')::TEXT AS "leadName",
    NULLIF(TRIM(l."mã_kh_ra_đơn"), '')::TEXT AS "customerCode",
    (NULLIF(TRIM(l."mã_kh_ra_đơn"), '') IS NOT NULL) AS "isConverted",
    CASE
        WHEN NULLIF(TRIM(l."số_điện_thoại"), '') IS NOT NULL
        THEN '***' || RIGHT(TRIM(l."số_điện_thoại"), 4)
        ELSE NULL
    END AS "maskedPhone",
    NULLIF(TRIM(l."địa_chỉ_khu_vực"), '')::TEXT AS "region",
    NULLIF(TRIM(l."món_mô_hình_quán"), '')::TEXT AS "projectModelName",
    NULLIF(TRIM(l."mặt_hàng_quan_tâm"), '')::TEXT AS "interestedItems",
    NULLIF(TRIM(l."trạng_thái_hiện_tại"), '')::TEXT AS "currentStatus",
    NULLIF(TRIM(l."chi_nhánh_chuyển_đổi"), '')::TEXT AS "convertedBranchName",
    COALESCE(l."giá_trị_đơn_1", 0)::NUMERIC(18, 2) AS "order1ValueVnd",
    COALESCE(l."giá_trị_đơn_2", 0)::NUMERIC(18, 2) AS "order2ValueVnd",
    COALESCE(l."giá_trị_đơn_3", 0)::NUMERIC(18, 2) AS "order3ValueVnd",
    COALESCE(l."giá_trị_tb_đơn", 0)::NUMERIC(18, 2) AS "avgOrderValueVnd",
    {{ toHcmTimestamptz('l."updateddate"') }} AS "updatedAt"
FROM {{ source('pmkDwRaw', 'customerLeadsImport') }} AS l
