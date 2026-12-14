WITH "numbered" AS (
    SELECT
        a.*,
        ROW_NUMBER() OVER (
            ORDER BY a."purchaseAt" NULLS LAST, a."customerCode", a."invoiceCode", a."refreshedAt"
        ) AS "auditSeq",
        ROW_NUMBER() OVER (
            PARTITION BY COALESCE(a."branchName", ''), COALESCE(a."customerCode", ''), COALESCE(a."invoiceCode", ''), COALESCE(CAST(a."purchaseAt" AS VARCHAR), '')
            ORDER BY a."refreshedAt" DESC NULLS LAST
        ) AS "dupSeq"
    FROM {{ ref('stgCustomerComplianceAudit') }} AS a
)

SELECT
    MD5(CONCAT(
        COALESCE("branchName", ''), '|',
        COALESCE("customerCode", ''), '|',
        COALESCE("invoiceCode", ''), '|',
        COALESCE(CAST("purchaseAt" AS VARCHAR), ''), '|',
        CAST("dupSeq" AS VARCHAR)
    )) AS "complianceAuditSk",
    "auditSeq",
    "branchName",
    "customerCode",
    "invoiceCode",
    "purchaseAt",
    "purchaseDateKey",
    "auditGroup",
    "customerType",
    "customerCreatedBy",
    "customerCreatedAt",
    "customerModifiedAt",
    "defaultPriceBook",
    "invoicePriceBook",
    "invoiceSalesChannel",
    "maskedTaxCode",
    "maskedNationalId",
    "taxNote",
    "invalidTaxNote",
    "topPriceBook",
    "topPriceBookPct",
    "distinctPriceBooksUsed",
    "priceBookUsageDetail",
    "defaultPriceBookPct",
    "topSalesChannel",
    "topSalesChannelPct",
    "salesChannelUsageDetail",
    "refreshedAt"
FROM "numbered"
