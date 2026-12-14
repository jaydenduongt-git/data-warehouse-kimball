SELECT
    f."invoicePaymentSk",
    f."paymentId",
    f."invoiceId",
    f."paymentCode",
    f."transAt",
    f."transDateKey",
    d."fullDate" AS "transDate",
    d."yearMonth",
    ba."bankName",
    ba."maskedAccountNumber",
    f."paymentMethod",
    f."statusLabel",
    f."amountVnd",
    f."currencyCode"
FROM {{ ref('factInvoicePayments') }} AS f
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = f."transDateKey"
LEFT JOIN {{ ref('dimBankAccount') }} AS ba ON ba."bankAccountSk" = f."bankAccountSk"
