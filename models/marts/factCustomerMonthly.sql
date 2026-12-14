WITH "customerBounds" AS (
    SELECT
        o."customerSk",
        MIN(d."yearMonth") AS "cohortYearMonth",
        MIN(d."monthStartDate") AS "cohortMonthStart",
        MIN(o."eventDate") AS "firstQualifyingOrderDate",
        MAX(CASE WHEN o."hasPreApiHistory" THEN 1 ELSE 0 END) AS "hasPreApiHistoryFlag"
    FROM {{ ref('factCustomerOrders') }} AS o
    INNER JOIN {{ ref('dimDate') }} AS d
        ON d."dateKey" = o."dateKey"
    WHERE o."isQualifyingLifecycleOrder" = TRUE
    GROUP BY o."customerSk"
),

"calendarMonths" AS (
    SELECT DISTINCT
        "yearMonth",
        "monthStartDate",
        "monthEndDate"
    FROM {{ ref('dimDate') }}
    WHERE "monthStartDate" >= (SELECT MIN("cohortMonthStart") FROM "customerBounds")
      AND "monthStartDate" <= (
          SELECT MAX(d."monthStartDate")
          FROM {{ ref('factCustomerOrders') }} AS o
          INNER JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = o."dateKey"
          WHERE o."isQualifyingLifecycleOrder" = TRUE
      )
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
    INNER JOIN {{ ref('dimDate') }} AS d
        ON d."dateKey" = o."dateKey"
    WHERE o."isQualifyingLifecycleOrder" = TRUE
    GROUP BY o."customerSk", d."yearMonth"
),

"monthlyReturns" AS (
    SELECT
        r."customerSk",
        d."yearMonth",
        SUM(r."netReturnAmount") AS "monthReturnVnd"
    FROM {{ ref('factReturnLines') }} AS r
    INNER JOIN {{ ref('dimDate') }} AS d
        ON d."dateKey" = r."dateKey"
    WHERE r."statusCode" = 1
      AND r."reportingStatus" = 'included'
    GROUP BY r."customerSk", d."yearMonth"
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
        CAST(
            (EXTRACT(YEAR FROM cm."monthStartDate") - EXTRACT(YEAR FROM cb."cohortMonthStart")) * 12
            + (EXTRACT(MONTH FROM cm."monthStartDate") - EXTRACT(MONTH FROM cb."cohortMonthStart"))
        AS INTEGER) AS "monthsSinceAcquisition",
        COALESCE(mo."monthOrderCount", 0) AS "monthOrderCount",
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
        END AS "lifecycleSegment"
    FROM "customerBounds" AS cb
    INNER JOIN "calendarMonths" AS cm
        ON cm."monthStartDate" >= cb."cohortMonthStart"
    LEFT JOIN {{ ref('dimCustomer') }} AS c
        ON c."customerSk" = cb."customerSk"
    LEFT JOIN "monthlyOrders" AS mo
        ON mo."customerSk" = cb."customerSk"
       AND mo."yearMonth" = cm."yearMonth"
    LEFT JOIN "monthlyReturns" AS mr
        ON mr."customerSk" = cb."customerSk"
       AND mr."yearMonth" = cm."yearMonth"
),

"cumulative" AS (
    SELECT
        s.*,
        SUM(s."monthOrderCount") OVER (
            PARTITION BY s."customerSk"
            ORDER BY s."monthStartDate"
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS "lifetimeOrderCount",
        SUM(s."monthNetSalesVnd" - s."monthReturnVnd") OVER (
            PARTITION BY s."customerSk"
            ORDER BY s."monthStartDate"
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS "lifetimeNetRevenueVnd",
        MAX(s."monthLastOrderDate") OVER (
            PARTITION BY s."customerSk"
            ORDER BY s."monthStartDate"
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS "lastOrderAtAsOfMonthEnd",
        MAX(s."monthLastOrderDate") OVER (
            PARTITION BY s."customerSk"
            ORDER BY s."monthStartDate"
            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
        ) AS "prevMonthLastOrderDate"
    FROM "spine" AS s
),

"states" AS (
    SELECT
        c.*,
        CASE
            WHEN c."lastOrderAtAsOfMonthEnd" IS NOT NULL
            THEN CAST(GREATEST(0, (LEAST(c."monthEndDate", CURRENT_DATE) - CAST(c."lastOrderAtAsOfMonthEnd" AS DATE))) AS INTEGER)
            ELSE NULL
        END AS "daysSinceLastOrder",
        CASE
            WHEN c."prevMonthLastOrderDate" IS NOT NULL
            THEN CAST(GREATEST(0, ((c."monthStartDate" - 1) - CAST(c."prevMonthLastOrderDate" AS DATE))) AS INTEGER)
            ELSE NULL
        END AS "prevMonthDaysSinceLastOrder"
    FROM "cumulative" AS c
)

SELECT
    MD5(CONCAT("customerSk", '|', "yearMonth")) AS "customerMonthSk",
    "customerSk",
    "yearMonth",
    "monthStartDate",
    "monthEndDate",
    "cohortYearMonth",
    "monthsSinceAcquisition",
    "lifecycleSegment",
    "hasPreApiHistory",
    "monthOrderCount",
    "monthNetSalesVnd",
    "monthReturnVnd",
    CAST(("monthNetSalesVnd" - "monthReturnVnd") AS NUMERIC(18, 2)) AS "monthNetRevenueVnd",
    "monthOwedVnd" AS "currentOwedOnMonthOrdersVnd",
    "lifetimeOrderCount",
    "lifetimeNetRevenueVnd",
    "lastOrderAtAsOfMonthEnd",
    "daysSinceLastOrder",
    CASE
        WHEN "monthsSinceAcquisition" = 0 THEN 'NEW'
        WHEN "monthOrderCount" > 0
             AND "prevMonthDaysSinceLastOrder" > CASE WHEN "lifecycleSegment" = 'B2B' THEN 180 ELSE 90 END
        THEN 'REACTIVATED'
        WHEN "daysSinceLastOrder" <= CASE WHEN "lifecycleSegment" = 'B2B' THEN 60 ELSE 30 END
        THEN 'ACTIVE_REPEAT'
        WHEN "daysSinceLastOrder" <= CASE WHEN "lifecycleSegment" = 'B2B' THEN 180 ELSE 90 END
        THEN 'AT_RISK'
        ELSE 'CHURNED'
    END AS "lifecycleState"
FROM "states"
