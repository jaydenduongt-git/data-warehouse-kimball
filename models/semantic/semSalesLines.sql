-- DEC-007: Semantic view filters reportingStatus = 'included' only and omits raw PII
SELECT
    f."salesLineSk",
    f."invoiceId",
    f."invoiceCode",
    f."detailId",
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
    f."grossAmount",
    f."allocatedDiscountAmount",
    f."allocatedSurchargeAmount",
    f."netSalesAmount",
    f."unitCostVnd",
    f."cogsAmountVnd",
    f."currencyCode",
    f."statusCode",
    f."sourceSystem",
    f."eventDate"
FROM {{ ref('factSalesLines') }} AS f
LEFT JOIN {{ ref('dimProject') }} AS p
    ON f."projectSk" = p."projectSk"
WHERE f."reportingStatus" = 'included'
  AND f."isRevenueRecognized" = TRUE
