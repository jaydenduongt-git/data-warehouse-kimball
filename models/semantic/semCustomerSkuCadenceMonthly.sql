SELECT
    s."customerSkuMonthSk",
    s."customerSk",
    c."customerCode",
    c."customerName",
    c."customerType",
    c."customerGroupName",
    c."maskedPhone",
    COALESCE(b."branchName", 'Unknown Branch') AS "branchName",
    s."canonicalProductSk",
    s."canonicalProductCode",
    s."canonicalProductName",
    s."baseUnit",
    s."yearMonth",
    s."monthStartDate",
    s."monthEndDate",
    s."asOfDate",
    s."monthSkuQtyBase",
    s."monthSkuPurchaseDays",
    s."monthSkuOrderCount",
    s."monthSkuNetSalesVnd",
    s."avgSkuQtyPerOrder",
    s."avgSkuQtyPerPurchaseDay",
    s."lastSkuPurchaseDate",
    s."lastSkuQtyBase",
    s."lifetimeSkuPurchaseDays",
    s."skuCadenceDays",
    s."estimatedDailyUsage",
    s."estimatedCoverageDays",
    s."nextSkuExpectedDate",
    s."skuReminderDate",
    s."skuCadenceConfidence",
    s."suggestedReorderQtyBase",
    s."skuReminderStatus"
FROM {{ ref('factCustomerSkuCadenceMonthly') }} AS s
LEFT JOIN {{ ref('dimCustomer') }} AS c
    ON c."customerSk" = s."customerSk"
LEFT JOIN {{ ref('dimBranch') }} AS b
    ON b."branchId" = c."branchId"
