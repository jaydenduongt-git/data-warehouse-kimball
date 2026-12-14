-- DEC-007: Semantic view filters reportingStatus = 'included' only and omits raw PII
SELECT
    f."returnLineSk",
    f."returnId",
    f."returnCode",
    f."returnDetailId",
    f."invoiceId",
    f."isUnlinkedInvoice",
    f."dateKey",
    f."customerSk",
    f."projectSk",
    p."projectCode",
    p."projectName",
    f."productId",
    f."productCode",
    f."branchId",
    f."quantity",
    f."unitPrice",
    f."returnSubTotal",
    f."allocatedReturnDiscount",
    f."netReturnAmount",
    f."currencyCode",
    f."statusCode",
    f."eventDate"
FROM {{ ref('factReturnLines') }} AS f
LEFT JOIN {{ ref('dimProject') }} AS p
    ON f."projectSk" = p."projectSk"
WHERE f."reportingStatus" = 'included'
  AND f."isRevenueRecognized" = TRUE
