SELECT
    MD5(CAST("comboLineId" AS VARCHAR)) AS "salesLineComboSk",
    "comboLineId",
    "invoiceId",
    "productId",
    "productCode",
    "quantity",
    "unitPriceVnd",
    "subTotalVnd",
    "taxAmountVnd",
    'VND' AS "currencyCode",
    "updatedDate"
FROM {{ ref('stgInvoiceDetailCombos') }}
