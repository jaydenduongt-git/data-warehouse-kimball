WITH "rankedHeaders" AS (
    SELECT
        sr.*,
        ROW_NUMBER() OVER (
            PARTITION BY sr."returnCode"
            ORDER BY sr."returnDate" DESC NULLS LAST, sr."updatedDate" DESC NULLS LAST
        ) AS "rn"
    FROM {{ ref('stgSupplierReturns') }} AS sr
)

SELECT
    MD5(h."returnCode") AS "supplierReturnSk",
    h."returnCalendarDate",
    h."returnDateKey",
    h."returnDate",
    h."returnCode",
    COALESCE(b."branchSk", MD5('-1')) AS "branchSk",
    h."branchName",
    COALESCE(s."supplierSk", MD5('-1')) AS "supplierSk",
    h."supplierCode",
    h."supplierName",
    h."returnedBy",
    h."createdBy",
    h."grossReturnAmountVnd",
    h."headerDiscountAmountVnd",
    h."supplierPayableAmountVnd",
    h."statusLabel",
    h."statusRaw",
    'VND' AS "currencyCode",
    h."updatedDate"
FROM "rankedHeaders" AS h
LEFT JOIN {{ ref('dimBranch') }} AS b
    ON LOWER(TRIM(b."branchName")) = LOWER(TRIM(h."branchName"))
LEFT JOIN {{ ref('dimSupplier') }} AS s
    ON s."supplierCode" = h."supplierCode"
WHERE h."rn" = 1
