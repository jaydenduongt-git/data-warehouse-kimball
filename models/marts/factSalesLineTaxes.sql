SELECT
    MD5(CAST("taxLineId" AS VARCHAR)) AS "salesLineTaxSk",
    "taxLineId",
    "invoiceDetailId",
    "invoiceId",
    "taxId",
    "taxName",
    "detailTaxVnd",
    "taxValueVnd",
    "taxRate",
    "subTotalAfterTaxVnd",
    'VND' AS "currencyCode",
    "updatedDate"
FROM {{ ref('stgInvoiceDetailTaxes') }}
