SELECT
    f."cashflowSk",
    f."cashflowId",
    f."cashflowCode",
    f."transDate",
    f."transDateKey",
    d."fullDate" AS "transCalendarDate",
    d."yearMonth",
    b."branchName",
    f."partnerType",
    f."partnerName",
    f."cashGroup",
    f."origin",
    f."paymentMethod",
    f."amountVnd",
    f."statusLabel",
    f."currencyCode"
FROM {{ ref('factCashflow') }} AS f
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = f."transDateKey"
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchSk" = f."branchSk"
WHERE f."usedForFinancialReporting" = TRUE
