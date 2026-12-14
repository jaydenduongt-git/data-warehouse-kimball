WITH "numbered" AS (
    SELECT
        sr.*,
        ROW_NUMBER() OVER (
            PARTITION BY sr."returnCode", sr."productCode"
            ORDER BY sr."returnDate" DESC NULLS LAST, sr."lineTotalVnd" DESC
        ) AS "lineSeq"
    FROM {{ ref('stgSupplierReturns') }} AS sr
)

SELECT
    MD5(CONCAT(n."returnCode", '|', n."productCode", '|', CAST(n."lineSeq" AS VARCHAR))) AS "supplierReturnLineSk",
    n."returnCalendarDate",
    n."returnDateKey",
    n."returnDate",
    n."returnCode",
    COALESCE(b."branchSk", MD5('-1')) AS "branchSk",
    n."branchName",
    COALESCE(s."supplierSk", MD5('-1')) AS "supplierSk",
    n."supplierCode",
    n."supplierName",
    COALESCE(p."productSk", MD5('-1')) AS "productSk",
    n."productCode",
    n."quantity",
    n."returnPriceVnd",
    n."lineDiscountVnd",
    n."lineDiscountPct",
    n."lineTotalVnd",
    n."statusLabel",
    n."statusRaw",
    'VND' AS "currencyCode",
    n."updatedDate"
FROM "numbered" AS n
LEFT JOIN {{ ref('dimBranch') }} AS b
    ON LOWER(TRIM(b."branchName")) = LOWER(TRIM(n."branchName"))
LEFT JOIN {{ ref('dimSupplier') }} AS s
    ON s."supplierCode" = n."supplierCode"
LEFT JOIN {{ ref('dimProduct') }} AS p
    ON p."productCode" = n."productCode"
