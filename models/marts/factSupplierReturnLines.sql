WITH "numbered" AS (
    SELECT
        sr.*,
        ROW_NUMBER() OVER (
            PARTITION BY sr."returnCode", sr."productCode"
            ORDER BY sr."returnAt" DESC NULLS LAST, sr."lineTotalVnd" DESC
        ) AS "lineSeq"
    FROM {{ ref('stgSupplierReturns') }} AS sr
)

SELECT
    MD5(CONCAT(n."returnCode", '|', n."productCode", '|', CAST(n."lineSeq" AS VARCHAR))) AS "supplierReturnLineSk",
    n."returnDate",
    n."returnDateKey",
    n."returnAt",
    n."returnCode",
    n."branchName",
    n."supplierCode",
    n."supplierName",
    COALESCE(p."productSk", MD5('-1')) AS "productSk",
    n."productCode",
    n."quantity",
    n."returnPriceVnd",
    n."lineDiscountVnd",
    n."lineTotalVnd",
    n."statusLabel",
    'VND' AS "currencyCode",
    n."updatedAt"
FROM "numbered" AS n
LEFT JOIN {{ ref('dimProduct') }} AS p
    ON p."productCode" = n."productCode"
