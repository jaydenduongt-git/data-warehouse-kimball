WITH "numbered" AS (
    SELECT
        a.*,
        ROW_NUMBER() OVER (
            ORDER BY a."purchaseDate" NULLS LAST, a."customerCode", a."invoiceCode", a."refreshedDate"
        ) AS "auditSeq",
        ROW_NUMBER() OVER (
            PARTITION BY COALESCE(a."branchName", ''), COALESCE(a."customerCode", ''), COALESCE(a."invoiceCode", ''), COALESCE(CAST(a."purchaseDate" AS VARCHAR), '')
            ORDER BY a."refreshedDate" DESC NULLS LAST
        ) AS "dupSeq"
    FROM {{ ref('stgCustomerComplianceAudit') }} AS a
)

SELECT
    MD5(CONCAT(
        COALESCE("branchName", ''), '|',
        COALESCE("customerCode", ''), '|',
        COALESCE("invoiceCode", ''), '|',
        COALESCE(CAST("purchaseDate" AS VARCHAR), ''), '|',
        CAST("dupSeq" AS VARCHAR)
    )) AS "complianceAuditSk",
    "auditSeq",
    "branchName",
    "customerCode",
    "invoiceCode",
    "purchaseDate",
    "purchaseDateKey",
    "auditGroup",
    "customerType",
    "customerCreatedBy",
    "customerCreatedDate",
    "customerModifiedDate",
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
    "refreshedDate"
FROM "numbered"
