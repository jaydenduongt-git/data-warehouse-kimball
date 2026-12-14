SELECT
    d."invoiceDeliverySk",
    d."invoiceId",
    d."invoiceCode",
    d."dateKey",
    dt."fullDate" AS "invoiceDate",
    b."branchName",
    d."deliveryStatusValue",
    d."deliveryStatusCode",
    d."deliveryServiceType",
    d."deliveryPartnerCode",
    d."deliveryPartnerName",
    d."usingPriceCod",
    d."deliveryWeightGram",
    d."deliveryLengthCm",
    d."deliveryWidthCm",
    d."deliveryHeightCm"
FROM {{ ref('factInvoiceDelivery') }} AS d
LEFT JOIN {{ ref('dimDate') }} AS dt ON dt."dateKey" = d."dateKey"
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchSk" = d."branchSk"
