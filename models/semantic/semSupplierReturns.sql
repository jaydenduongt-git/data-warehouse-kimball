SELECT
    f."supplierReturnSk",
    f."returnDate",
    f."returnDateKey",
    d."yearMonth",
    f."returnAt",
    f."returnCode",
    f."branchName",
    f."supplierCode",
    f."supplierName",
    f."returnedBy",
    f."createdBy",
    f."grossReturnAmountVnd",
    f."headerDiscountAmountVnd",
    f."supplierPayableAmountVnd",
    f."statusLabel",
    f."statusRaw",
    f."currencyCode"
FROM {{ ref('factSupplierReturns') }} AS f
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = f."returnDateKey"
