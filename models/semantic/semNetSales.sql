SELECT
    CONCAT('INVOICE|', s."salesLineSk") AS "netSalesLineSk",
    'INVOICE' AS "transactionType",
    s."invoiceId" AS "docId",
    s."invoiceCode" AS "docCode",
    s."detailId" AS "docDetailId",
    s."statusCode",
    s."isRevenueRecognized",
    s."isQuantityRecognized",
    s."dateKey",
    d."fullDate" AS "reportDate",
    d."yearMonth",
    d."calendarYear",
    d."calendarQuarter",
    d."isWorkingDay",
    d."isTetHoliday",
    s."eventDate",
    s."branchId",
    b."branchName",
    s."soldByUserId",
    u."displayName" AS "soldByName",
    s."saleChannelName",
    s."invoicePriceList",
    c."customerCode",
    c."customerName",
    c."customerGroupName",
    p."productCode",
    p."productName",
    p."categoryName",
    CASE WHEN s."isQuantityRecognized" THEN s."quantity" ELSE CAST(0 AS NUMERIC(18, 4)) END AS "invoiceQuantity",
    CAST(0 AS NUMERIC(18, 4)) AS "returnQuantity",
    CASE WHEN s."isQuantityRecognized" THEN s."quantity" ELSE CAST(0 AS NUMERIC(18, 4)) END AS "netQuantity",
    CASE WHEN s."isRevenueRecognized" THEN s."netSalesAmount" ELSE CAST(0 AS NUMERIC(18, 2)) END AS "invoiceRevenueVnd",
    CAST(0 AS NUMERIC(18, 2)) AS "returnAmountVnd",
    CASE WHEN s."isRevenueRecognized" THEN s."netSalesAmount" ELSE CAST(0 AS NUMERIC(18, 2)) END AS "netSalesVnd",
    CASE WHEN s."isQuantityRecognized" THEN s."cogsAmountVnd" ELSE CAST(0 AS NUMERIC(18, 2)) END AS "cogsVnd",
    (
        CASE WHEN s."isRevenueRecognized" THEN s."netSalesAmount" ELSE CAST(0 AS NUMERIC(18, 2)) END
        - CASE WHEN s."isQuantityRecognized" THEN s."cogsAmountVnd" ELSE CAST(0 AS NUMERIC(18, 2)) END
    ) AS "grossMarginVnd",
    s."currencyCode"
FROM {{ ref('factSalesLines') }} AS s
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = s."dateKey"
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchId" = s."branchId"
LEFT JOIN {{ ref('dimUser') }} AS u ON u."userId" = s."soldByUserId"
LEFT JOIN {{ ref('dimCustomer') }} AS c ON c."customerSk" = s."customerSk"
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productId" = s."productId"
WHERE s."reportingStatus" = 'included'
  AND s."isRevenueRecognized" = TRUE

UNION ALL

SELECT
    CONCAT('RETURN|', r."returnLineSk") AS "netSalesLineSk",
    'RETURN' AS "transactionType",
    r."returnId" AS "docId",
    r."returnCode" AS "docCode",
    r."returnDetailId" AS "docDetailId",
    r."statusCode",
    r."isRevenueRecognized",
    r."isQuantityRecognized",
    r."dateKey",
    d."fullDate" AS "reportDate",
    d."yearMonth",
    d."calendarYear",
    d."calendarQuarter",
    d."isWorkingDay",
    d."isTetHoliday",
    r."eventDate",
    r."branchId",
    b."branchName",
    r."soldByUserId",
    u."displayName" AS "soldByName",
    r."saleChannelName",
    r."invoicePriceList",
    c."customerCode",
    c."customerName",
    c."customerGroupName",
    p."productCode",
    p."productName",
    p."categoryName",
    CAST(0 AS NUMERIC(18, 4)) AS "invoiceQuantity",
    CASE WHEN r."isQuantityRecognized" THEN r."quantity" ELSE CAST(0 AS NUMERIC(18, 4)) END AS "returnQuantity",
    CASE WHEN r."isQuantityRecognized" THEN -r."quantity" ELSE CAST(0 AS NUMERIC(18, 4)) END AS "netQuantity",
    CAST(0 AS NUMERIC(18, 2)) AS "invoiceRevenueVnd",
    CASE WHEN r."isRevenueRecognized" THEN r."netReturnAmount" ELSE CAST(0 AS NUMERIC(18, 2)) END AS "returnAmountVnd",
    CASE WHEN r."isRevenueRecognized" THEN -r."netReturnAmount" ELSE CAST(0 AS NUMERIC(18, 2)) END AS "netSalesVnd",
    CASE WHEN r."isQuantityRecognized" THEN -r."cogsReversalVnd" ELSE CAST(0 AS NUMERIC(18, 2)) END AS "cogsVnd",
    (
        CASE WHEN r."isRevenueRecognized" THEN -r."netReturnAmount" ELSE CAST(0 AS NUMERIC(18, 2)) END
        - CASE WHEN r."isQuantityRecognized" THEN -r."cogsReversalVnd" ELSE CAST(0 AS NUMERIC(18, 2)) END
    ) AS "grossMarginVnd",
    r."currencyCode"
FROM {{ ref('factReturnLines') }} AS r
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = r."dateKey"
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchId" = r."branchId"
LEFT JOIN {{ ref('dimUser') }} AS u ON u."userId" = r."soldByUserId"
LEFT JOIN {{ ref('dimCustomer') }} AS c ON c."customerSk" = r."customerSk"
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productId" = r."productId"
WHERE r."reportingStatus" = 'included'
  AND r."isRevenueRecognized" = TRUE
