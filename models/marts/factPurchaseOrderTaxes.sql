SELECT
    MD5(CAST("poTaxLineId" AS VARCHAR)) AS "poTaxLineSk",
    "poTaxLineId",
    "purchaseOrderDetailId",
    "purchaseOrderId",
    "taxId",
    "detailTaxVnd",
    'VND' AS "currencyCode",
    "updatedAt"
FROM {{ ref('stgPurchaseOrderDetailTaxes') }}
