SELECT
    MD5(CONCAT(i."sourceSystem", '|', CAST(i."invoiceId" AS VARCHAR))) AS "invoiceBalanceSk",
    i."sourceSystem",
    i."invoiceId",
    i."invoiceCode",
    i."eventDate",
    {{ toDateKey('i."eventDate"') }} AS "eventDateKey",
    COALESCE(b."branchSk", MD5('-1')) AS "branchSk",
    COALESCE(i."branchId", -1) AS "branchId",
    COALESCE(c."customerSk", CASE WHEN i."customerCode" = 'WALKIN' THEN MD5('WALKIN') ELSE MD5('-1') END) AS "customerSk",
    i."customerCode",
    i."statusCode",
    i."statusValue",
    i."invoiceTotal",
    i."totalPayment",
    i."remainingOwedVnd",
    i."advanceOverpaidVnd",
    i."headerDiscount",
    'VND' AS "currencyCode",
    i."updatedDate"
FROM {{ ref('stgInvoices') }} AS i
LEFT JOIN {{ ref('dimBranch') }} AS b
    ON b."branchId" = i."branchId"
LEFT JOIN {{ ref('dimCustomer') }} AS c
    ON c."customerCode" = i."customerCode"
