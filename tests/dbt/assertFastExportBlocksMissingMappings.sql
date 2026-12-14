SELECT
    "salesLineSk",
    "invoiceId",
    "companyCode",
    "fastCustomerCode",
    "fastProductCode",
    "invoiceExportStatus"
FROM {{ ref('semInvoiceAccountingExport') }}
WHERE
    "invoiceExportStatus" = 'Ready: Hợp lệ xuất FAST'
    AND (
        "companyCode" IS NULL
        OR "fastCustomerCode" IS NULL
        OR "fastProductCode" IS NULL
    )
