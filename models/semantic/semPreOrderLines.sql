SELECT
    f."preOrderLineSk",
    f."preOrderId",
    f."preOrderCode",
    f."orderDate",
    f."orderDateKey",
    d."fullDate" AS "orderCalendarDate",
    d."yearMonth",
    b."branchName",
    c."customerCode",
    c."customerName",
    p."productCode",
    p."productName",
    p."categoryName",
    f."statusLabel",
    f."usingCod",
    f."quantity",
    f."unitPriceVnd",
    f."discountVnd",
    f."subTotalVnd",
    f."currencyCode"
FROM {{ ref('factPreOrderLines') }} AS f
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = f."orderDateKey"
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchSk" = f."branchSk"
LEFT JOIN {{ ref('dimCustomer') }} AS c ON c."customerSk" = f."customerSk"
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productSk" = f."productSk"
