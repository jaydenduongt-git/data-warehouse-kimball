SELECT
    "customerSk",
    COUNT(*) AS "rowCount"
FROM {{ ref('semCustomerCallQueue') }}
GROUP BY "customerSk"
HAVING COUNT(*) > 1
