SELECT
    MD5(CONCAT('kiotvietApi|', CAST(d."invoiceId" AS VARCHAR))) AS "invoiceDeliverySk",
    d."invoiceId",
    d."invoiceCode",
    d."dateKey",
    COALESCE(b."branchSk", MD5('-1')) AS "branchSk",
    COALESCE(d."branchId", -1) AS "branchId",
    d."deliveryStatusValue",
    d."deliveryStatusCode",
    d."deliveryServiceType",
    d."deliveryPartnerCode",
    d."deliveryPartnerName",
    d."usingPriceCod",
    d."deliveryWeightGram",
    d."deliveryLengthCm",
    d."deliveryWidthCm",
    d."deliveryHeightCm",
    d."updatedDate"
FROM {{ ref('stgInvoiceDelivery') }} AS d
LEFT JOIN {{ ref('dimBranch') }} AS b
    ON b."branchId" = d."branchId"
