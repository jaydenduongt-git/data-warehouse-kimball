WITH "hcmToday" AS (
    SELECT LEAST(
        CAST((CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE),
        COALESCE(
            (SELECT MAX("purchaseDate") FROM {{ ref('intCustomerPurchaseDays') }}),
            CAST((CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE)
        )
    ) AS "todayDate"
),

"customerBounds" AS (
    SELECT
        o."customerSk",
        MIN(d."yearMonth") AS "cohortYearMonth",
        MIN(d."monthStartDate") AS "cohortMonthStart",
        MIN(o."eventDate") AS "firstQualifyingOrderDate",
        MAX(CASE WHEN o."hasPreApiHistory" THEN 1 ELSE 0 END) AS "hasPreApiHistoryFlag"
    FROM {{ ref('factCustomerOrders') }} AS o
    CROSS JOIN "hcmToday" AS t
    INNER JOIN {{ ref('dimDate') }} AS d
        ON d."dateKey" = o."dateKey"
    WHERE o."isQualifyingLifecycleOrder" = TRUE
      AND CAST((o."eventDate" AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE) <= t."todayDate"
    GROUP BY o."customerSk"
),

"calendarMonths" AS (
    SELECT DISTINCT
        d."yearMonth",
        d."monthStartDate",
        d."monthEndDate"
    FROM {{ ref('dimDate') }} AS d
    CROSS JOIN "hcmToday" AS t
    WHERE d."monthStartDate" >= (SELECT MIN("cohortMonthStart") FROM "customerBounds")
      AND d."monthStartDate" <= t."todayDate"
),

"monthlyOrders" AS (
    SELECT
        o."customerSk",
        d."yearMonth",
        COUNT(*) AS "monthOrderCount",
        SUM(o."netSalesVnd") AS "monthNetSalesVnd",
        SUM(o."remainingOwedVnd") AS "monthOwedVnd",
        MAX(o."eventDate") AS "monthLastOrderDate"
    FROM {{ ref('factCustomerOrders') }} AS o
    CROSS JOIN "hcmToday" AS t
    INNER JOIN {{ ref('dimDate') }} AS d
        ON d."dateKey" = o."dateKey"
    WHERE o."isQualifyingLifecycleOrder" = TRUE
      AND CAST((o."eventDate" AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE) <= t."todayDate"
    GROUP BY o."customerSk", d."yearMonth"
),

"monthlyPurchaseDays" AS (
    SELECT
        "customerSk",
        "yearMonth",
        COUNT(*) AS "monthPurchaseDays",
        MAX("purchaseDate") AS "monthMaxPurchaseDate"
    FROM {{ ref('intCustomerPurchaseDays') }}
    GROUP BY "customerSk", "yearMonth"
),

"monthlyReturns" AS (
    SELECT
        r."customerSk",
        d."yearMonth",
        SUM(r."netReturnAmount") AS "monthReturnVnd"
    FROM {{ ref('factReturnLines') }} AS r
    CROSS JOIN "hcmToday" AS t
    INNER JOIN {{ ref('dimDate') }} AS d
        ON d."dateKey" = r."dateKey"
    WHERE r."statusCode" = 1
      AND r."reportingStatus" = 'included'
      AND CAST((r."eventDate" AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE) <= t."todayDate"
    GROUP BY r."customerSk", d."yearMonth"
),

"skuMonthlySummary" AS (
    SELECT
        "customerSk",
        "yearMonth",
        SUM(CASE WHEN "monthSkuPurchaseDays" > 0 THEN 1 ELSE 0 END) AS "monthDistinctSkuCount",
        SUM(CASE WHEN "skuReminderStatus" IN ('DUE', 'CALL_NOW') THEN 1 ELSE 0 END) AS "dueSkuCount",
        SUM(CASE WHEN "skuReminderStatus" = 'CALL_NOW' THEN 1 ELSE 0 END) AS "overdueSkuCount",
        MIN(CASE WHEN "skuReminderStatus" IN ('DUE', 'CALL_NOW') THEN "skuReminderDate" END) AS "earliestSkuReminderDate",
        MIN(CASE WHEN "skuReminderStatus" IN ('NOT_DUE', 'DUE', 'CALL_NOW') THEN "nextSkuExpectedDate" END) AS "nextExpectedSkuDate",
        SUM(CASE WHEN "skuReminderStatus" IN ('DUE', 'CALL_NOW') AND "skuCadenceConfidence" = 'HIGH' THEN 1 ELSE 0 END) AS "highConfidenceDueSkuCount"
    FROM {{ ref('factCustomerSkuCadenceMonthly') }}
    GROUP BY "customerSk", "yearMonth"
),

"spine" AS (
    SELECT
        cb."customerSk",
        cb."cohortYearMonth",
        cb."cohortMonthStart",
        cb."firstQualifyingOrderDate",
        (cb."hasPreApiHistoryFlag" = 1) AS "hasPreApiHistory",
        cm."yearMonth",
        cm."monthStartDate",
        cm."monthEndDate",
        LEAST(cm."monthEndDate", (SELECT "todayDate" FROM "hcmToday")) AS "asOfDate",
        CAST(
            (EXTRACT(YEAR FROM cm."monthStartDate") - EXTRACT(YEAR FROM cb."cohortMonthStart")) * 12
            + (EXTRACT(MONTH FROM cm."monthStartDate") - EXTRACT(MONTH FROM cb."cohortMonthStart"))
        AS INTEGER) AS "monthsSinceAcquisition",
        COALESCE(mo."monthOrderCount", 0) AS "monthOrderCount",
        COALESCE(mpd."monthPurchaseDays", 0) AS "monthPurchaseDays",
        mpd."monthMaxPurchaseDate",
        CAST(COALESCE(mo."monthNetSalesVnd", 0) AS NUMERIC(18, 2)) AS "monthNetSalesVnd",
        CAST(COALESCE(mr."monthReturnVnd", 0) AS NUMERIC(18, 2)) AS "monthReturnVnd",
        CAST(COALESCE(mo."monthOwedVnd", 0) AS NUMERIC(18, 2)) AS "monthOwedVnd",
        mo."monthLastOrderDate",
        CASE
            WHEN LOWER(COALESCE(c."customerType", '')) LIKE '%doanh%'
              OR LOWER(COALESCE(c."customerGroupName", '')) LIKE '%sỉ%'
              OR LOWER(COALESCE(c."customerGroupName", '')) LIKE '%b2b%'
              OR LOWER(COALESCE(c."customerGroupName", '')) LIKE '%đại lý%'
            THEN 'B2B'
            ELSE 'RETAIL'
        END AS "lifecycleSegment",
        COALESCE(sms."monthDistinctSkuCount", 0) AS "monthDistinctSkuCount",
        COALESCE(sms."dueSkuCount", 0) AS "dueSkuCount",
        COALESCE(sms."overdueSkuCount", 0) AS "overdueSkuCount",
        sms."earliestSkuReminderDate",
        sms."nextExpectedSkuDate",
        COALESCE(sms."highConfidenceDueSkuCount", 0) AS "highConfidenceDueSkuCount"
    FROM "customerBounds" AS cb
    INNER JOIN "calendarMonths" AS cm
        ON cm."monthStartDate" >= cb."cohortMonthStart"
    LEFT JOIN {{ ref('dimCustomer') }} AS c
        ON c."customerSk" = cb."customerSk"
    LEFT JOIN "monthlyOrders" AS mo
        ON mo."customerSk" = cb."customerSk"
       AND mo."yearMonth" = cm."yearMonth"
    LEFT JOIN "monthlyPurchaseDays" AS mpd
        ON mpd."customerSk" = cb."customerSk"
       AND mpd."yearMonth" = cm."yearMonth"
    LEFT JOIN "monthlyReturns" AS mr
        ON mr."customerSk" = cb."customerSk"
       AND mr."yearMonth" = cm."yearMonth"
    LEFT JOIN "skuMonthlySummary" AS sms
        ON sms."customerSk" = cb."customerSk"
       AND sms."yearMonth" = cm."yearMonth"
),

"cumulative" AS (
    SELECT
        s.*,
        SUM(s."monthOrderCount") OVER (
            PARTITION BY s."customerSk"
            ORDER BY s."monthStartDate"
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS "lifetimeOrderCount",
        SUM(s."monthPurchaseDays") OVER (
            PARTITION BY s."customerSk"
            ORDER BY s."monthStartDate"
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS "lifetimePurchaseDays",
        SUM(s."monthNetSalesVnd" - s."monthReturnVnd") OVER (
            PARTITION BY s."customerSk"
            ORDER BY s."monthStartDate"
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS "lifetimeNetRevenueVnd",
        MAX(s."monthLastOrderDate") OVER (
            PARTITION BY s."customerSk"
            ORDER BY s."monthStartDate"
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS "lastOrderDateAsOfMonthEnd",
        MAX(s."monthLastOrderDate") OVER (
            PARTITION BY s."customerSk"
            ORDER BY s."monthStartDate"
            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
        ) AS "prevMonthLastOrderDate",
        MAX(s."monthMaxPurchaseDate") OVER (
            PARTITION BY s."customerSk"
            ORDER BY s."monthStartDate"
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS "lastPurchaseDate"
    FROM "spine" AS s
),

"rollingCounts" AS (
    SELECT
        p."customerSk",
        cm."yearMonth",
        COUNT(*) FILTER (WHERE p."purchaseDate" > LEAST(cm."monthEndDate", t."todayDate") - 7) AS "rolling7dPurchaseDays",
        COUNT(*) FILTER (WHERE p."purchaseDate" > LEAST(cm."monthEndDate", t."todayDate") - 28) AS "rolling28dPurchaseDays",
        COUNT(*) AS "rolling90dPurchaseDays"
    FROM {{ ref('intCustomerPurchaseDays') }} AS p
    CROSS JOIN "hcmToday" AS t
    INNER JOIN "calendarMonths" AS cm
        ON p."purchaseDate" <= LEAST(cm."monthEndDate", t."todayDate")
       AND p."purchaseDate" > LEAST(cm."monthEndDate", t."todayDate") - 90
    GROUP BY p."customerSk", cm."yearMonth"
),

"rollingWindows" AS (
    SELECT
        c.*,
        pd."cadenceDays",
        pd."gapStdDev8",
        pd."validGapCount8",
        COALESCE(pd."cadenceConfidence", 'LOW') AS "cadenceConfidence",
        COALESCE(rw."rolling7dPurchaseDays", 0) AS "rolling7dPurchaseDays",
        COALESCE(rw."rolling28dPurchaseDays", 0) AS "rolling28dPurchaseDays",
        COALESCE(rw."rolling90dPurchaseDays", 0) AS "rolling90dPurchaseDays",
        CASE
            WHEN c."lastPurchaseDate" IS NOT NULL
            THEN CAST(GREATEST(0, (c."asOfDate" - c."lastPurchaseDate")) AS INTEGER)
            ELSE NULL
        END AS "daysSinceLastOrder",
        CASE
            WHEN c."prevMonthLastOrderDate" IS NOT NULL
            THEN CAST(GREATEST(0, ((c."monthStartDate" - 1) - CAST((c."prevMonthLastOrderDate" AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE))) AS INTEGER)
            ELSE NULL
        END AS "prevMonthDaysSinceLastOrder"
    FROM "cumulative" AS c
    LEFT JOIN {{ ref('intCustomerPurchaseDays') }} AS pd
        ON pd."customerSk" = c."customerSk"
       AND pd."purchaseDate" = c."lastPurchaseDate"
    LEFT JOIN "rollingCounts" AS rw
        ON rw."customerSk" = c."customerSk"
       AND rw."yearMonth" = c."yearMonth"
),

"withLifecycle" AS (
    SELECT
        r.*,
        CASE
            WHEN r."monthsSinceAcquisition" = 0 THEN 'NEW'
            WHEN r."monthOrderCount" > 0
                 AND r."prevMonthDaysSinceLastOrder" > CASE WHEN r."lifecycleSegment" = 'B2B' THEN 180 ELSE 90 END
            THEN 'REACTIVATED'
            WHEN r."daysSinceLastOrder" <= CASE WHEN r."lifecycleSegment" = 'B2B' THEN 60 ELSE 30 END
            THEN 'ACTIVE_REPEAT'
            WHEN r."daysSinceLastOrder" <= CASE WHEN r."lifecycleSegment" = 'B2B' THEN 180 ELSE 90 END
            THEN 'AT_RISK'
            ELSE 'CHURNED'
        END AS "lifecycleState",
        CASE
            WHEN r."cadenceDays" IS NOT NULL AND r."cadenceDays" > 0
            THEN CAST(ROUND(7.0 / r."cadenceDays", 2) AS NUMERIC(8, 2))
            ELSE NULL
        END AS "purchasesPerWeek",
        CASE
            WHEN r."cadenceDays" IS NOT NULL AND r."cadenceDays" > 0
            THEN CAST(ROUND(30.0 / r."cadenceDays", 2) AS NUMERIC(8, 2))
            ELSE NULL
        END AS "purchasesPerMonth",
        CASE
            WHEN r."cadenceDays" IS NOT NULL AND r."cadenceDays" > 0
            THEN r."lastPurchaseDate" + CAST(CEIL(r."cadenceDays") AS INTEGER)
            ELSE NULL
        END AS "nextExpectedPurchaseDate",
        CASE
            WHEN r."cadenceDays" IS NOT NULL AND r."cadenceDays" > 0
            THEN GREATEST(1, CAST(ROUND(r."cadenceDays" * 0.25) AS INTEGER))
            ELSE NULL
        END AS "graceDays"
    FROM "rollingWindows" AS r
)

SELECT
    MD5(CONCAT("customerSk", '|', "yearMonth")) AS "customerMonthSk",
    "customerSk",
    "yearMonth",
    "monthStartDate",
    "monthEndDate",
    "asOfDate",
    "cohortYearMonth",
    "monthsSinceAcquisition",
    "lifecycleSegment",
    "hasPreApiHistory",
    "monthOrderCount",
    "monthPurchaseDays",
    "rolling7dPurchaseDays",
    "rolling28dPurchaseDays",
    "rolling90dPurchaseDays",
    "monthNetSalesVnd",
    "monthReturnVnd",
    CAST(("monthNetSalesVnd" - "monthReturnVnd") AS NUMERIC(18, 2)) AS "monthNetRevenueVnd",
    "monthOwedVnd" AS "currentOwedOnMonthOrdersVnd",
    "lifetimeOrderCount",
    "lifetimePurchaseDays",
    "lifetimeNetRevenueVnd",
    "lastOrderDateAsOfMonthEnd",
    "lastOrderDateAsOfMonthEnd" AS "lastOrderAtAsOfMonthEnd",
    "lastPurchaseDate",
    "daysSinceLastOrder",
    "lifecycleState",
    "cadenceDays",
    "purchasesPerWeek",
    "purchasesPerMonth",
    CASE
        WHEN "lifetimePurchaseDays" = 1 THEN 'ONE_TIME'
        WHEN "lifetimePurchaseDays" < 3 OR "cadenceDays" IS NULL THEN 'INSUFFICIENT_HISTORY'
        WHEN COALESCE("gapStdDev8", 0) > ("cadenceDays" * 1.0) AND COALESCE("validGapCount8", 0) >= 3 THEN 'IRREGULAR'
        WHEN "cadenceDays" <= 1.2 THEN '7x/week'
        WHEN "cadenceDays" <= 1.6 THEN '5-6x/week'
        WHEN "cadenceDays" <= 2.7 THEN '3-4x/week'
        WHEN "cadenceDays" <= 4.5 THEN '2x/week'
        WHEN "cadenceDays" <= 9.0 THEN '1x/week'
        WHEN "cadenceDays" <= 18.0 THEN '2-3x/month'
        WHEN "cadenceDays" <= 35.0 THEN '1x/month'
        ELSE 'EVERY_2_3_MONTHS'
    END AS "purchaseFrequencyLabel",
    "cadenceConfidence",
    "nextExpectedPurchaseDate",
    "graceDays",
    CASE
        WHEN "nextExpectedPurchaseDate" IS NOT NULL AND "graceDays" IS NOT NULL
        THEN "nextExpectedPurchaseDate" + "graceDays"
        ELSE NULL
    END AS "callReminderDate",
    CASE
        WHEN "nextExpectedPurchaseDate" IS NOT NULL AND "graceDays" IS NOT NULL
        THEN CAST(GREATEST(0, ("asOfDate" - ("nextExpectedPurchaseDate" + "graceDays"))) AS INTEGER)
        ELSE NULL
    END AS "daysOverdue",
    CASE
        WHEN "cadenceDays" IS NULL OR "nextExpectedPurchaseDate" IS NULL THEN 'NO_CADENCE'
        WHEN "lifecycleState" = 'CHURNED'
             OR "daysSinceLastOrder" > GREATEST(14, CAST(ROUND("cadenceDays" * 3) AS INTEGER)) THEN 'LAPSED'
        WHEN "asOfDate" < "nextExpectedPurchaseDate" THEN 'NOT_DUE'
        WHEN "asOfDate" < ("nextExpectedPurchaseDate" + "graceDays") THEN 'DUE'
        ELSE 'CALL_NOW'
    END AS "callReminderStatus",
    "monthDistinctSkuCount",
    "dueSkuCount",
    "overdueSkuCount",
    "earliestSkuReminderDate",
    "nextExpectedSkuDate",
    "highConfidenceDueSkuCount"
FROM "withLifecycle"
