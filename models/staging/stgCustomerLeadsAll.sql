SELECT
    ROW_NUMBER() OVER (
        ORDER BY l."ngày__tiếp_nhận" NULLS LAST, l."nguồn_lead", l."tên_lead", l."updateddate"
    ) AS "leadSeq",
    {{ toHcmTimestamptz('l."ngày__tiếp_nhận"') }} AS "receivedDate",
    {{ toDateKey('l."ngày__tiếp_nhận"') }} AS "receivedDateKey",
    NULLIF(TRIM(l."nguồn_lead"), '')::TEXT AS "leadSource",
    NULLIF(TRIM(l."tên_lead"), '')::TEXT AS "leadName",
    NULLIF(TRIM(l."tên_khách"), '')::TEXT AS "leadCustomerName",
    NULLIF(TRIM(l."mã_kh_ra_đơn"), '')::TEXT AS "customerCode",
    (NULLIF(TRIM(l."mã_kh_ra_đơn"), '') IS NOT NULL) AS "isConverted",
    {{ maskTail('l."số_điện_thoại"') }} AS "maskedPhone",
    NULLIF(TRIM(l."địa_chỉ_khu_vực"), '')::TEXT AS "region",
    NULLIF(TRIM(l."món_mô_hình_quán"), '')::TEXT AS "projectModelName",
    NULLIF(TRIM(l."mặt_hàng_quan_tâm"), '')::TEXT AS "interestedItems",
    NULLIF(TRIM(l."trạng_thái_hiện_tại"), '')::TEXT AS "currentStatus",
    NULLIF(TRIM(l."chi_nhánh_chuyển_đổi"), '')::TEXT AS "convertedBranchName",
    NULLIF(TRIM(l."nv_kết_nối_zalo"), '')::TEXT AS "zaloRep",
    NULLIF(TRIM(l."nv_chi_nhánh_tiếp_nhận"), '')::TEXT AS "branchRep",
    {{ toHcmTimestamptz('l."ngày_chuyển_chi_nhánh"') }} AS "branchTransferDate",
    {{ toHcmTimestamptz('l."ngày_ra_đơn_1"') }} AS "order1Date",
    {{ toHcmTimestamptz('l."ngày_ra_đơn_2"') }} AS "order2Date",
    {{ toHcmTimestamptz('l."ngày_ra_đơn_3"') }} AS "order3Date",
    COALESCE(l."giá_trị_đơn_1", 0)::NUMERIC(18, 2) AS "order1ValueVnd",
    COALESCE(l."giá_trị_đơn_2", 0)::NUMERIC(18, 2) AS "order2ValueVnd",
    COALESCE(l."giá_trị_đơn_3", 0)::NUMERIC(18, 2) AS "order3ValueVnd",
    COALESCE(l."giá_trị_tb_đơn", 0)::NUMERIC(18, 2) AS "avgOrderValueVnd",
    l."thời_gian_tái_mua_tb_(ngày)"::NUMERIC(10, 2) AS "avgRepurchaseDays",
    NULLIF(TRIM(l."đánh_giá_sản_phẩm"), '')::TEXT AS "productRating",
    NULLIF(TRIM(l."đánh_giá_dịch_vụ"), '')::TEXT AS "serviceRating",
    NULLIF(TRIM(l."hành_động_tiếp_theo"), '')::TEXT AS "nextAction",
    NULLIF(TRIM(l."lý_do_không_chuyển_đổi_chăm_sóc"), '')::TEXT AS "nonConversionReason",
    NULLIF(TRIM(l."vấn_đề_lưu_ý_khác"), '')::TEXT AS "otherNotes",
    CASE
        WHEN TRIM(COALESCE(l."ngày_follow_tiếp_theo", '')) ~ '^\d{4}-\d{2}-\d{2}'
        THEN {{ toHcmTimestamptz('TRIM(l."ngày_follow_tiếp_theo")::TIMESTAMP') }}
        ELSE NULL
    END AS "nextFollowUpDate",
    CASE
        WHEN TRIM(COALESCE(l."ngày_hậu_mãi", '')) ~ '^\d{4}-\d{2}-\d{2}'
        THEN {{ toHcmTimestamptz('TRIM(l."ngày_hậu_mãi")::TIMESTAMP') }}
        ELSE NULL
    END AS "afterSalesDate",
    CASE
        WHEN TRIM(COALESCE(l."ngày_cập_nhật_cuối", '')) ~ '^\d{4}-\d{2}-\d{2}'
        THEN {{ toHcmTimestamptz('TRIM(l."ngày_cập_nhật_cuối")::TIMESTAMP') }}
        ELSE NULL
    END AS "lastLeadUpdateDate",
    l."snapshot_month"::TEXT AS "snapshotMonth",
    {{ toHcmTimestamptz('l."month_end_snapshot"') }} AS "monthEndSnapshotDate",
    {{ toHcmTimestamptz('l."updateddate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'customerLeadsImport') }} AS l
