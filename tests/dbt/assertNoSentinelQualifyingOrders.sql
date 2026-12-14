SELECT
    "customerOrderSk",
    "invoiceId",
    "customerCode",
    "customerSk"
FROM {{ ref('factCustomerOrders') }}
WHERE
    "isQualifyingLifecycleOrder" = TRUE
    AND "customerSk" IN (MD5('-1'), MD5('WALKIN'))
