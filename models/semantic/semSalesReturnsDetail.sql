SELECT
    CONCAT('INVOICE|', s."salesLineSk") AS "detailRowSk",
    'Sale' AS "transactionType",
    s."invoiceId" AS "docId",
    s."invoiceCode" AS "docCode",
    s."detailId" AS "docDetailId",
    s."statusCode",
    s."dateKey",
    d."fullDate" AS "reportDate",
    d."yearMonth",
    d."dayOfMonth",
    d."weekOfYear",
    d."calendarQuarter",
    d."calendarYear",
    d."isWorkingDay",
    d."isTetHoliday",
    s."eventDate",
    s."branchId",
    b."branchName",
    s."soldByUserId",
    u."displayName" AS "soldByName",
    CAST(NULL AS BIGINT) AS "receivedByUserId",
    CAST(NULL AS VARCHAR) AS "receivedByName",
    s."saleChannelName",
    s."invoicePriceList",
    c."customerCode",
    c."customerName",
    c."customerType",
    c."customerGroupName",
    c."maskedTaxCode",
    c."maskedNationalId",
    p."productId",
    p."productCode",
    p."productName",
    p."categoryName",
    s."quantity",
    s."unitPrice",
    s."grossBeforeLineDiscountVnd",
    s."lineDiscountTotalVnd",
    s."grossAmount",
    s."allocatedDiscountAmount",
    s."allocatedSurchargeAmount",
    s."netUnitPriceVnd",
    s."netSalesAmount",
    CAST(0 AS NUMERIC(18, 2)) AS "netReturnAmount",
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
    CONCAT('RETURN|', r."returnLineSk") AS "detailRowSk",
    'Return' AS "transactionType",
    r."returnId" AS "docId",
    r."returnCode" AS "docCode",
    r."returnDetailId" AS "docDetailId",
    r."statusCode",
    r."dateKey",
    d."fullDate" AS "reportDate",
    d."yearMonth",
    d."dayOfMonth",
    d."weekOfYear",
    d."calendarQuarter",
    d."calendarYear",
    d."isWorkingDay",
    d."isTetHoliday",
    r."eventDate",
    r."branchId",
    b."branchName",
    r."soldByUserId",
    su."displayName" AS "soldByName",
    r."receivedByUserId",
    ru."displayName" AS "receivedByName",
    r."saleChannelName",
    r."invoicePriceList",
    c."customerCode",
    c."customerName",
    c."customerType",
    c."customerGroupName",
    c."maskedTaxCode",
    c."maskedNationalId",
    p."productId",
    p."productCode",
    p."productName",
    p."categoryName",
    r."quantity",
    r."unitPrice",
    CAST(0 AS NUMERIC(18, 2)) AS "grossBeforeLineDiscountVnd",
    CAST(0 AS NUMERIC(18, 2)) AS "lineDiscountTotalVnd",
    r."returnSubTotal" AS "grossAmount",
    r."allocatedReturnDiscount" AS "allocatedDiscountAmount",
    CAST(0 AS NUMERIC(18, 2)) AS "allocatedSurchargeAmount",
    r."unitPrice" AS "netUnitPriceVnd",
    CAST(0 AS NUMERIC(18, 2)) AS "netSalesAmount",
    r."netReturnAmount",
    r."currencyCode"
FROM {{ ref('factReturnLines') }} AS r
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = r."dateKey"
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchId" = r."branchId"
LEFT JOIN {{ ref('dimUser') }} AS su ON su."userId" = r."soldByUserId"
LEFT JOIN {{ ref('dimUser') }} AS ru ON ru."userId" = r."receivedByUserId"
LEFT JOIN {{ ref('dimCustomer') }} AS c ON c."customerSk" = r."customerSk"
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productId" = r."productId"
WHERE r."reportingStatus" = 'included'
  AND r."isRevenueRecognized" = TRUE
