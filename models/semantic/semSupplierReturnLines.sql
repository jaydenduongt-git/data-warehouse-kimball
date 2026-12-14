SELECT
    f."supplierReturnLineSk",
    f."returnCalendarDate",
    f."returnDateKey",
    d."yearMonth",
    f."returnCode",
    f."branchName",
    f."supplierCode",
    f."supplierName",
    p."productCode",
    p."productName",
    p."categoryName",
    f."quantity",
    f."returnPriceVnd",
    f."lineDiscountVnd",
    f."lineDiscountPct",
    f."lineTotalVnd",
    f."statusLabel",
    f."statusRaw",
    f."currencyCode"
FROM {{ ref('factSupplierReturnLines') }} AS f
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = f."returnDateKey"
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productSk" = f."productSk"
