SELECT
    f."invoiceBalanceSk",
    f."sourceSystem",
    f."invoiceId",
    f."invoiceCode",
    f."eventDate",
    f."eventDateKey",
    d."fullDate" AS "invoiceDate",
    d."yearMonth",
    b."branchName",
    c."customerCode",
    c."customerName",
    c."customerGroupName",
    f."statusValue",
    f."invoiceTotal",
    f."totalPayment",
    f."remainingOwedVnd",
    f."advanceOverpaidVnd",
    f."headerDiscount",
    f."currencyCode"
FROM {{ ref('factInvoiceBalances') }} AS f
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = f."eventDateKey"
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchSk" = f."branchSk"
LEFT JOIN {{ ref('dimCustomer') }} AS c ON c."customerSk" = f."customerSk"
