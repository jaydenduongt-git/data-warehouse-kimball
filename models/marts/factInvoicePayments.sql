SELECT
    MD5(CAST(ip."paymentId" AS VARCHAR)) AS "invoicePaymentSk",
    ip."paymentId",
    ip."invoiceId",
    ip."paymentCode",
    ip."transAt",
    ip."transDateKey",
    COALESCE(ba."bankAccountSk", MD5('-1')) AS "bankAccountSk",
    ip."bankAccountId",
    ip."paymentMethod",
    ip."statusCode",
    ip."statusLabel",
    ip."amountVnd",
    'VND' AS "currencyCode",
    ip."updatedAt"
FROM {{ ref('stgInvoicePayments') }} AS ip
LEFT JOIN {{ ref('dimBankAccount') }} AS ba
    ON ba."bankAccountId" = ip."bankAccountId"
