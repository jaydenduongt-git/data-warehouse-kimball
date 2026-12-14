SELECT
    NULLIF(TRIM(l."mã_kh_ra_đơn"), '')::TEXT AS "customerCode",
    NULLIF(TRIM(l."nguồn_lead"), '')::TEXT AS "leadSource",
    NULLIF(TRIM(l."món_mô_hình_quán"), '')::TEXT AS "projectModelName",
    NULLIF(TRIM(l."chi_nhánh_chuyển_đổi"), '')::TEXT AS "convertedBranchName",
    {{ toHcmTimestamptz('l."updateddate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'customerLeadsImport') }} AS l
WHERE NULLIF(TRIM(l."mã_kh_ra_đơn"), '') IS NOT NULL
