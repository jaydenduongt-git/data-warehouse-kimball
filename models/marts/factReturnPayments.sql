SELECT
    MD5(CAST(rp."paymentId" AS VARCHAR)) AS "returnPaymentSk",
    rp."paymentId",
    rp."returnId",
    rp."paymentCode",
    rp."transDate",
    rp."transDateKey",
    COALESCE(ba."bankAccountSk", MD5('-1')) AS "bankAccountSk",
    rp."bankAccountId",
    rp."paymentMethod",
    rp."statusCode",
    rp."statusLabel",
    rp."amountVnd",
    'VND' AS "currencyCode",
    rp."updatedDate"
FROM {{ ref('stgReturnPayments') }} AS rp
LEFT JOIN {{ ref('dimBankAccount') }} AS ba
    ON ba."bankAccountId" = rp."bankAccountId"
