SELECT
    f."returnPaymentSk",
    f."paymentId",
    f."returnId",
    f."paymentCode",
    f."transDate",
    f."transDateKey",
    d."fullDate" AS "transCalendarDate",
    d."yearMonth",
    ba."bankName",
    ba."maskedAccountNumber",
    f."paymentMethod",
    f."statusLabel",
    f."amountVnd",
    f."currencyCode"
FROM {{ ref('factReturnPayments') }} AS f
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = f."transDateKey"
LEFT JOIN {{ ref('dimBankAccount') }} AS ba ON ba."bankAccountSk" = f."bankAccountSk"
