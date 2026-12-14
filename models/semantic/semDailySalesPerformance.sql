SELECT
    ns."branchId",
    ns."branchName",
    ns."soldByUserId",
    COALESCE(ns."soldByName", 'UNKNOWN') AS "soldByName",
    ns."reportDate",
    ns."yearMonth",
    d."dayOfMonth",
    SUM(ns."invoiceRevenueVnd") AS "invoiceRevenueVnd",
    SUM(ns."returnAmountVnd") AS "returnAmountVnd",
    SUM(ns."netSalesVnd") AS "netSalesVnd",
    SUM(ns."invoiceQuantity") AS "invoiceQuantity",
    SUM(ns."returnQuantity") AS "returnQuantity",
    SUM(ns."netQuantity") AS "netQuantity"
FROM {{ ref('semNetSales') }} AS ns
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = ns."dateKey"
GROUP BY
    ns."branchId",
    ns."branchName",
    ns."soldByUserId",
    COALESCE(ns."soldByName", 'UNKNOWN'),
    ns."reportDate",
    ns."yearMonth",
    d."dayOfMonth"
