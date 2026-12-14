WITH "branchCompany" AS (
    SELECT
        "companyId",
        "branchId",
        "companyCode",
        "companyName",
        "effectiveFrom",
        "effectiveTo",
        "createdDate"
    FROM {{ ref('stgAcctCompanies') }}
    WHERE "branchId" IS NOT NULL
      AND "isActive" = TRUE
),

"salesWithCompany" AS (
    SELECT
        s."salesLineSk",
        s."invoiceId",
        s."invoiceCode",
        s."eventDate",
        s."dateKey",
        s."branchId",
        s."customerSk",
        s."productId",
        s."quantity",
        s."netSalesAmount",
        d."fullDate" AS "invoiceDate",
        bc."companyCode",
        bc."companyName",
        ROW_NUMBER() OVER (
            PARTITION BY s."salesLineSk"
            ORDER BY bc."effectiveFrom" DESC NULLS LAST, bc."createdDate" DESC NULLS LAST, bc."companyId" DESC
        ) AS "bcRn"
    FROM {{ ref('factSalesLines') }} AS s
    LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = s."dateKey"
    LEFT JOIN "branchCompany" AS bc
        ON bc."branchId" = s."branchId"
        AND d."fullDate" >= bc."effectiveFrom"
        AND (bc."effectiveTo" IS NULL OR d."fullDate" <= bc."effectiveTo")
    WHERE s."reportingStatus" = 'included'
      AND s."statusCode" = 1
),

"dedupCustomerXwalk" AS (
    SELECT
        "companyCode",
        "kiotCustomerCode",
        "fastCustomerCode",
        "fastCustomerName",
        ROW_NUMBER() OVER (
            PARTITION BY "companyCode", "kiotCustomerCode"
            ORDER BY "updatedDate" DESC, "crosswalkId" DESC
        ) AS "rn"
    FROM {{ ref('xwalkCustomer') }}
    WHERE "mappingStatus" IN ('manually_confirmed', 'approved', 'matched')
),

"dedupProductXwalk" AS (
    SELECT
        "companyCode",
        "kiotProductCode",
        "fastProductCode",
        "fastProductName",
        ROW_NUMBER() OVER (
            PARTITION BY "companyCode", "kiotProductCode"
            ORDER BY "updatedDate" DESC, "crosswalkId" DESC
        ) AS "rn"
    FROM {{ ref('xwalkProduct') }}
    WHERE "mappingStatus" IN ('manually_confirmed', 'approved', 'matched')
)

SELECT
    s."salesLineSk",
    s."invoiceId",
    s."invoiceCode",
    s."eventDate",
    s."invoiceDate",
    b."branchName",
    s."companyCode",
    s."companyName",
    c."customerCode" AS "kiotCustomerCode",
    c."customerName" AS "kiotCustomerName",
    xc."fastCustomerCode",
    xc."fastCustomerName",
    p."productCode" AS "kiotProductCode",
    p."productName" AS "kiotProductName",
    p."unit" AS "unitName",
    xp."fastProductCode",
    xp."fastProductName",
    s."quantity",
    s."netSalesAmount",
    (s."companyCode" IS NULL OR xc."fastCustomerCode" IS NULL OR xp."fastProductCode" IS NULL) AS "hasMappingConflict",
    SUM(
        CASE WHEN s."companyCode" IS NULL OR xc."fastCustomerCode" IS NULL OR xp."fastProductCode" IS NULL THEN 1 ELSE 0 END
    ) OVER (PARTITION BY s."invoiceId") AS "invoiceUnmappedLineCount",
    CASE
        WHEN SUM(
            CASE WHEN s."companyCode" IS NULL OR xc."fastCustomerCode" IS NULL OR xp."fastProductCode" IS NULL THEN 1 ELSE 0 END
        ) OVER (PARTITION BY s."invoiceId") > 0
        THEN 'Blocked: Hóa đơn bị kẹt do thiếu mapping (Cty/KH/SP)'
        ELSE 'Ready: Hợp lệ xuất FAST'
    END AS "invoiceExportStatus",
    CASE
        WHEN s."companyCode" IS NULL THEN 'Missing Branch Company Mapping'
        WHEN xc."fastCustomerCode" IS NULL AND xp."fastProductCode" IS NULL THEN 'Missing Customer & Product Crosswalk'
        WHEN xc."fastCustomerCode" IS NULL THEN 'Missing Customer Crosswalk'
        WHEN xp."fastProductCode" IS NULL THEN 'Missing Product Crosswalk'
        ELSE 'Ready'
    END AS "mappingStatus"
FROM "salesWithCompany" AS s
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchId" = s."branchId"
LEFT JOIN {{ ref('dimCustomer') }} AS c ON c."customerSk" = s."customerSk"
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productId" = s."productId"
LEFT JOIN "dedupCustomerXwalk" AS xc
    ON xc."kiotCustomerCode" = c."customerCode"
    AND xc."companyCode" = s."companyCode"
    AND xc."rn" = 1
LEFT JOIN "dedupProductXwalk" AS xp
    ON xp."kiotProductCode" = p."productCode"
    AND xp."companyCode" = s."companyCode"
    AND xp."rn" = 1
WHERE s."bcRn" = 1
