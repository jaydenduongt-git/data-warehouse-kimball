SELECT
    o."customerOrderSk",
    o."invoiceId",
    o."invoiceCode",
    o."sourceSystem",
    o."dateKey",
    d."fullDate" AS "orderDate",
    d."yearMonth",
    o."eventDate",
    b."branchName",
    u."displayName" AS "soldByName",
    o."saleChannelName",
    o."invoicePriceList",
    c."customerCode",
    c."customerName",
    c."customerGroupName",
    c."customerType",
    o."statusCode",
    o."statusValue",
    o."hasLineItems",
    o."isPreApiImport",
    o."hasPreApiHistory",
    o."isQualifyingLifecycleOrder",
    o."customerOrderSeq",
    o."daysSincePrevOrder",
    o."isFirstOrder",
    o."isRepeatOrder",
    o."lineCount",
    o."orderQuantity",
    o."netSalesVnd",
    o."cogsVnd",
    o."invoiceTotal",
    o."totalPayment",
    o."remainingOwedVnd",
    o."advanceOverpaidVnd"
FROM {{ ref('factCustomerOrders') }} AS o
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = o."dateKey"
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchSk" = o."branchSk"
LEFT JOIN {{ ref('dimUser') }} AS u ON u."userId" = o."soldByUserId"
LEFT JOIN {{ ref('dimCustomer') }} AS c ON c."customerSk" = o."customerSk"
WHERE o."reportingStatus" = 'included'
  AND o."statusCode" IN (1, 3)
