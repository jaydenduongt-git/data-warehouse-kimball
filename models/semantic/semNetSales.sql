SELECT
    CONCAT('INVOICE|', s."salesLineSk") AS "netSalesLineSk",
    'INVOICE' AS "transactionType",
    s."invoiceId" AS "docId",
    s."invoiceCode" AS "docCode",
    s."detailId" AS "docDetailId",
    s."dateKey",
    d."fullDate" AS "reportDate",
    d."yearMonth",
    d."calendarYear",
    d."calendarQuarter",
    d."isWorkingDay",
    d."isTetHoliday",
    s."eventAt",
    b."branchName",
    u."displayName" AS "soldByName",
    s."saleChannelName",
    s."invoicePriceList",
    c."customerCode",
    c."customerName",
    c."customerGroupName",
    p."productCode",
    p."productName",
    p."categoryName",
    s."quantity" AS "invoiceQuantity",
    CAST(0 AS NUMERIC(18, 4)) AS "returnQuantity",
    s."quantity" AS "netQuantity",
    s."netSalesAmount" AS "invoiceRevenueVnd",
    CAST(0 AS NUMERIC(18, 2)) AS "returnAmountVnd",
    s."netSalesAmount" AS "netSalesVnd",
    s."cogsAmountVnd" AS "cogsVnd",
    (s."netSalesAmount" - s."cogsAmountVnd") AS "grossMarginVnd",
    s."currencyCode"
FROM {{ ref('factSalesLines') }} AS s
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = s."dateKey"
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchId" = s."branchId"
LEFT JOIN {{ ref('dimUser') }} AS u ON u."userId" = s."soldByUserId"
LEFT JOIN {{ ref('dimCustomer') }} AS c ON c."customerSk" = s."customerSk"
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productId" = s."productId"
WHERE s."reportingStatus" = 'included'
  AND s."statusCode" = 1

UNION ALL

SELECT
    CONCAT('RETURN|', r."returnLineSk") AS "netSalesLineSk",
    'RETURN' AS "transactionType",
    r."returnId" AS "docId",
    r."returnCode" AS "docCode",
    r."returnDetailId" AS "docDetailId",
    r."dateKey",
    d."fullDate" AS "reportDate",
    d."yearMonth",
    d."calendarYear",
    d."calendarQuarter",
    d."isWorkingDay",
    d."isTetHoliday",
    r."eventAt",
    b."branchName",
    CAST(NULL AS VARCHAR) AS "soldByName",
    'Return' AS "saleChannelName",
    CAST(NULL AS VARCHAR) AS "invoicePriceList",
    c."customerCode",
    c."customerName",
    c."customerGroupName",
    p."productCode",
    p."productName",
    p."categoryName",
    CAST(0 AS NUMERIC(18, 4)) AS "invoiceQuantity",
    r."quantity" AS "returnQuantity",
    -r."quantity" AS "netQuantity",
    CAST(0 AS NUMERIC(18, 2)) AS "invoiceRevenueVnd",
    r."netReturnAmount" AS "returnAmountVnd",
    -r."netReturnAmount" AS "netSalesVnd",
    CAST(0 AS NUMERIC(18, 2)) AS "cogsVnd",
    -r."netReturnAmount" AS "grossMarginVnd",
    r."currencyCode"
FROM {{ ref('factReturnLines') }} AS r
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = r."dateKey"
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchId" = r."branchId"
LEFT JOIN {{ ref('dimCustomer') }} AS c ON c."customerSk" = r."customerSk"
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productId" = r."productId"
WHERE r."reportingStatus" = 'included'
  AND r."statusCode" = 1
