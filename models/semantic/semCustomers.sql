SELECT
    c."customerSk",
    c."sourceSystem",
    c."sourceCustomerId",
    c."customerCode",
    c."customerName",
    c."customerGroupName",
    b."branchName",
    c."debtVnd",
    c."customerOwedVnd",
    c."advancePaymentVnd",
    c."debtDays",
    c."totalInvoicedVnd",
    c."totalRevenueVnd",
    c."rewardPoint",
    c."totalPoint",
    c."lastTransactionAt",
    c."firstInvoiceAt",
    c."validInvoiceCount",
    c."nonValidInvoiceCount",
    c."isCurrent",
    c."updatedAt"
FROM {{ ref('dimCustomer') }} AS c
LEFT JOIN {{ ref('dimBranch') }} AS b
    ON b."branchId" = c."branchId"
