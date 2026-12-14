WITH "numbered" AS (
    SELECT
        a.*,
        ROW_NUMBER() OVER (
            ORDER BY a."purchaseAt" NULLS LAST, a."customerCode", a."invoiceCode", a."refreshedAt"
        ) AS "auditSeq"
    FROM {{ ref('stgCustomerComplianceAudit') }} AS a
)

SELECT
    MD5(CAST("auditSeq" AS VARCHAR)) AS "complianceAuditSk",
    "auditSeq",
    "branchName",
    "customerCode",
    "invoiceCode",
    "purchaseAt",
    "purchaseDateKey",
    "auditGroup",
    "customerType",
    "defaultPriceBook",
    "invoicePriceBook",
    "invoiceSalesChannel",
    "maskedTaxCode",
    "maskedNationalId",
    "invalidTaxNote",
    "topPriceBook",
    "topPriceBookPct",
    "distinctPriceBooksUsed",
    "defaultPriceBookPct",
    "topSalesChannel",
    "topSalesChannelPct",
    "refreshedAt"
FROM "numbered"
