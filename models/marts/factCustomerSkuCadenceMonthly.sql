WITH "hcmToday" AS (
    SELECT LEAST(
        CAST((CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE),
        COALESCE(
            (SELECT MAX("purchaseDate") FROM {{ ref('intCustomerSkuPurchaseDays') }}),
            CAST((CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE)
        )
    ) AS "todayDate"
),

"calendarMonths" AS (
    SELECT DISTINCT
        d."yearMonth",
        d."monthStartDate",
        d."monthEndDate"
    FROM {{ ref('dimDate') }} AS d
    CROSS JOIN "hcmToday" AS t
    WHERE d."monthStartDate" >= (SELECT DATE_TRUNC('month', MIN("purchaseDate")) FROM {{ ref('intCustomerSkuPurchaseDays') }})
      AND d."monthStartDate" <= t."todayDate"
),

"monthlySkuBase" AS (
    SELECT
        s."customerSk",
        s."canonicalProductSk",
        s."yearMonth",
        SUM(s."quantityBase") AS "monthSkuQtyBase",
        COUNT(*) AS "monthSkuPurchaseDays",
        SUM(s."skuOrderCount") AS "monthSkuOrderCount",
        SUM(s."skuNetSalesVnd") AS "monthSkuNetSalesVnd",
        MAX(s."purchaseDate") AS "monthMaxPurchaseDate"
    FROM {{ ref('intCustomerSkuPurchaseDays') }} AS s
    GROUP BY s."customerSk", s."canonicalProductSk", s."yearMonth"
),

"eligibleCarryForward" AS (
    SELECT
        "customerSk",
        "canonicalProductSk",
        MIN(CASE WHEN "skuPurchaseDaySeq" = 3 THEN "purchaseDate" END) AS "thirdPurchaseDate",
        MAX("purchaseDate") AS "latestSkuDate",
        MAX(
            CASE
                WHEN "estimatedDailyUsage" IS NOT NULL AND "estimatedDailyUsage" > 0 AND "quantityBase" > 0
                THEN CAST(ROUND("quantityBase" / "estimatedDailyUsage") AS INTEGER)
                WHEN "skuCadenceDays" IS NOT NULL
                THEN CAST(CEIL("skuCadenceDays") AS INTEGER)
                ELSE 180
            END
        ) AS "maxCoverageDays",
        MAX(COALESCE("skuCadenceDays", 0)) AS "maxCadenceDays"
    FROM {{ ref('intCustomerSkuPurchaseDays') }}
    GROUP BY "customerSk", "canonicalProductSk"
    HAVING COUNT(*) >= 3
),

"allSparseKeys" AS (
    SELECT
        "customerSk",
        "canonicalProductSk",
        "yearMonth"
    FROM "monthlySkuBase"

    UNION

    SELECT
        s."customerSk",
        s."canonicalProductSk",
        cm."yearMonth"
    FROM "eligibleCarryForward" AS s
    INNER JOIN "calendarMonths" AS cm
        ON cm."monthStartDate" >= DATE_TRUNC('month', s."thirdPurchaseDate")
       AND cm."monthStartDate" <= LEAST(
           s."latestSkuDate" + GREATEST(
               180,
               CAST(ROUND(GREATEST(COALESCE(s."maxCoverageDays", 180), COALESCE(s."maxCadenceDays", 0)) * 3) AS INTEGER) + 30
           ),
           (SELECT "todayDate" FROM "hcmToday")
       )
),

"pairsWithLastDate" AS (
    SELECT
        k."customerSk",
        k."canonicalProductSk",
        k."yearMonth",
        cm."monthStartDate",
        cm."monthEndDate",
        MAX(m."monthMaxPurchaseDate") OVER (
            PARTITION BY k."customerSk", k."canonicalProductSk"
            ORDER BY cm."monthStartDate"
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS "lastSkuPurchaseDate"
    FROM "allSparseKeys" AS k
    INNER JOIN "calendarMonths" AS cm
        ON cm."yearMonth" = k."yearMonth"
    LEFT JOIN "monthlySkuBase" AS m
        ON m."customerSk" = k."customerSk"
       AND m."canonicalProductSk" = k."canonicalProductSk"
       AND m."yearMonth" = k."yearMonth"
),

"asOfJoin" AS (
    SELECT
        p."customerSk",
        p."canonicalProductSk",
        p."yearMonth",
        p."monthStartDate",
        p."monthEndDate",
        COALESCE(m."monthSkuQtyBase", 0) AS "monthSkuQtyBase",
        COALESCE(m."monthSkuPurchaseDays", 0) AS "monthSkuPurchaseDays",
        COALESCE(m."monthSkuOrderCount", 0) AS "monthSkuOrderCount",
        COALESCE(m."monthSkuNetSalesVnd", 0) AS "monthSkuNetSalesVnd",
        lat."canonicalProductCode",
        lat."canonicalProductName",
        lat."baseUnit",
        p."lastSkuPurchaseDate",
        lat."quantityBase" AS "lastSkuQtyBase",
        lat."skuPurchaseDaySeq" AS "lifetimeSkuPurchaseDays",
        lat."validSkuGapCount",
        lat."skuCadenceDays",
        lat."estimatedDailyUsage",
        CASE
            WHEN lat."estimatedDailyUsage" IS NOT NULL AND lat."estimatedDailyUsage" > 0 AND lat."quantityBase" > 0
            THEN CAST(ROUND(lat."quantityBase" / lat."estimatedDailyUsage") AS INTEGER)
            WHEN lat."skuCadenceDays" IS NOT NULL
            THEN CAST(CEIL(lat."skuCadenceDays") AS INTEGER)
            ELSE NULL
        END AS "estimatedCoverageDays",
        CAST(
            CASE
                WHEN COALESCE(m."monthSkuOrderCount", 0) > 0
                THEN ROUND(m."monthSkuQtyBase" / m."monthSkuOrderCount", 4)
                ELSE 0
            END
        AS NUMERIC(18, 4)) AS "avgSkuQtyPerOrder",
        CAST(
            CASE
                WHEN COALESCE(m."monthSkuPurchaseDays", 0) > 0
                THEN ROUND(m."monthSkuQtyBase" / m."monthSkuPurchaseDays", 4)
                ELSE 0
            END
        AS NUMERIC(18, 4)) AS "avgSkuQtyPerPurchaseDay"
    FROM "pairsWithLastDate" AS p
    LEFT JOIN "monthlySkuBase" AS m
        ON m."customerSk" = p."customerSk"
       AND m."canonicalProductSk" = p."canonicalProductSk"
       AND m."yearMonth" = p."yearMonth"
    LEFT JOIN {{ ref('intCustomerSkuPurchaseDays') }} AS lat
        ON lat."customerSk" = p."customerSk"
       AND lat."canonicalProductSk" = p."canonicalProductSk"
       AND lat."purchaseDate" = p."lastSkuPurchaseDate"
),

"scored" AS (
    SELECT
        a.*,
        CASE
            WHEN a."lastSkuPurchaseDate" IS NOT NULL AND a."estimatedCoverageDays" IS NOT NULL
            THEN a."lastSkuPurchaseDate" + GREATEST(1, a."estimatedCoverageDays")
            ELSE NULL
        END AS "nextSkuExpectedDate",
        CASE
            WHEN a."lastSkuPurchaseDate" IS NOT NULL AND a."estimatedCoverageDays" IS NOT NULL
            THEN a."lastSkuPurchaseDate" + GREATEST(1, a."estimatedCoverageDays") + GREATEST(1, CAST(ROUND(a."estimatedCoverageDays" * 0.25) AS INTEGER))
            ELSE NULL
        END AS "skuReminderDate",
        CASE
            WHEN a."validSkuGapCount" >= 4 THEN 'HIGH'
            WHEN a."validSkuGapCount" >= 2 THEN 'MEDIUM'
            ELSE 'LOW'
        END AS "skuCadenceConfidence",
        CASE
            WHEN a."estimatedDailyUsage" IS NOT NULL AND a."skuCadenceDays" IS NOT NULL
            THEN CAST(ROUND(a."estimatedDailyUsage" * GREATEST(a."skuCadenceDays", 1), 2) AS NUMERIC(18, 2))
            ELSE a."lastSkuQtyBase"
        END AS "suggestedReorderQtyBase",
        LEAST(a."monthEndDate", (SELECT "todayDate" FROM "hcmToday")) AS "asOfDate"
    FROM "asOfJoin" AS a
)

SELECT
    MD5(CONCAT("customerSk", '|', "canonicalProductSk", '|', "yearMonth")) AS "customerSkuMonthSk",
    "customerSk",
    "canonicalProductSk",
    "canonicalProductCode",
    "canonicalProductName",
    "baseUnit",
    "yearMonth",
    "monthStartDate",
    "monthEndDate",
    "asOfDate",
    "monthSkuQtyBase",
    "monthSkuPurchaseDays",
    "monthSkuOrderCount",
    "monthSkuNetSalesVnd",
    "avgSkuQtyPerOrder",
    "avgSkuQtyPerPurchaseDay",
    "lastSkuPurchaseDate",
    "lastSkuQtyBase",
    "lifetimeSkuPurchaseDays",
    "skuCadenceDays",
    "estimatedDailyUsage",
    "estimatedCoverageDays",
    "nextSkuExpectedDate",
    "skuReminderDate",
    "skuCadenceConfidence",
    "suggestedReorderQtyBase",
    CASE
        WHEN "skuCadenceDays" IS NULL OR "nextSkuExpectedDate" IS NULL THEN 'NO_CADENCE'
        WHEN "asOfDate" < "nextSkuExpectedDate" THEN 'NOT_DUE'
        WHEN ("asOfDate" - "lastSkuPurchaseDate") > GREATEST(
            90,
            CAST(ROUND(GREATEST(COALESCE("estimatedCoverageDays", 0), "skuCadenceDays") * 3) AS INTEGER)
        ) THEN 'LAPSED'
        WHEN "asOfDate" < "skuReminderDate" THEN 'DUE'
        ELSE 'CALL_NOW'
    END AS "skuReminderStatus"
FROM "scored"
