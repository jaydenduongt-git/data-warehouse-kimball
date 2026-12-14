SELECT
    f."purchaseOrderLineSk",
    f."purchaseOrderId",
    f."purchaseOrderCode",
    f."purchaseAt",
    f."purchaseDateKey",
    d."fullDate" AS "purchaseDate",
    d."yearMonth",
    b."branchName",
    f."supplierCode",
    f."supplierName",
    p."productCode",
    p."productName",
    p."categoryName",
    f."batchName",
    f."expireDate",
    f."quantity",
    f."unitPriceVnd",
    f."grossLineVnd",
    f."currencyCode"
FROM {{ ref('factPurchaseOrderLines') }} AS f
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = f."purchaseDateKey"
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchSk" = f."branchSk"
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productSk" = f."productSk"
