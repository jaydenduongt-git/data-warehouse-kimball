SELECT
    'factCustomerMonthly' AS "modelName",
    "customerSk",
    "yearMonth",
    "lastPurchaseDate" AS "offendingDate",
    "asOfDate"
FROM {{ ref('factCustomerMonthly') }}
WHERE "lastPurchaseDate" > "asOfDate"
   OR "daysSinceLastOrder" < 0
   OR "daysOverdue" < 0
   OR "cadenceDays" < 0

UNION ALL

SELECT
    'factCustomerSkuCadenceMonthly' AS "modelName",
    "customerSk",
    "yearMonth",
    "lastSkuPurchaseDate" AS "offendingDate",
    "asOfDate"
FROM {{ ref('factCustomerSkuCadenceMonthly') }}
WHERE "lastSkuPurchaseDate" > "asOfDate"
   OR "skuCadenceDays" < 0
   OR "estimatedDailyUsage" < 0
