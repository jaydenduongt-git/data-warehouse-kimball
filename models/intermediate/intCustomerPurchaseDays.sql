{{ config(materialized='table') }}

WITH "hcmToday" AS (
    SELECT CAST((CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE) AS "todayDate"
),

"customerSegments" AS (
    SELECT
        "customerSk",
        CASE
            WHEN LOWER(COALESCE("customerType", '')) LIKE '%doanh%'
              OR LOWER(COALESCE("customerGroupName", '')) LIKE '%sỉ%'
              OR LOWER(COALESCE("customerGroupName", '')) LIKE '%b2b%'
              OR LOWER(COALESCE("customerGroupName", '')) LIKE '%đại lý%'
            THEN 180
            ELSE 90
        END AS "churnThresholdDays"
    FROM {{ ref('dimCustomer') }}
),

"dailyOrders" AS (
    SELECT
        o."customerSk",
        CAST((o."eventDate" AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE) AS "purchaseDate",
        COUNT(*) AS "invoiceCount",
        SUM(o."netSalesVnd") AS "dayNetSalesVnd",
        MAX(CASE WHEN o."hasPreApiHistory" THEN 1 ELSE 0 END) AS "hasPreApiHistoryFlag"
    FROM {{ ref('factCustomerOrders') }} AS o
    CROSS JOIN "hcmToday" AS t
    WHERE o."isQualifyingLifecycleOrder" = TRUE
      AND CAST((o."eventDate" AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE) <= t."todayDate"
    GROUP BY
        o."customerSk",
        CAST((o."eventDate" AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE)
),

"sequenced" AS (
    SELECT
        d."customerSk",
        d."purchaseDate",
        d."invoiceCount",
        d."dayNetSalesVnd",
        (d."hasPreApiHistoryFlag" = 1) AS "hasPreApiHistory",
        cs."churnThresholdDays",
        ROW_NUMBER() OVER (
            PARTITION BY d."customerSk"
            ORDER BY d."purchaseDate"
        ) AS "purchaseDaySeq",
        LAG(d."purchaseDate") OVER (
            PARTITION BY d."customerSk"
            ORDER BY d."purchaseDate"
        ) AS "prevPurchaseDate",
        COUNT(*) OVER (
            PARTITION BY d."customerSk"
            ORDER BY d."purchaseDate"
            RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW
        ) AS "rolling7dPurchaseDays",
        COUNT(*) OVER (
            PARTITION BY d."customerSk"
            ORDER BY d."purchaseDate"
            RANGE BETWEEN INTERVAL '27 days' PRECEDING AND CURRENT ROW
        ) AS "rolling28dPurchaseDays",
        COUNT(*) OVER (
            PARTITION BY d."customerSk"
            ORDER BY d."purchaseDate"
            RANGE BETWEEN INTERVAL '89 days' PRECEDING AND CURRENT ROW
        ) AS "rolling90dPurchaseDays"
    FROM "dailyOrders" AS d
    LEFT JOIN "customerSegments" AS cs
        ON cs."customerSk" = d."customerSk"
),

"withGaps" AS (
    SELECT
        s.*,
        CASE
            WHEN s."prevPurchaseDate" IS NOT NULL
            THEN (s."purchaseDate" - s."prevPurchaseDate")::INTEGER
            ELSE NULL
        END AS "gapDays",
        CASE
            WHEN s."prevPurchaseDate" IS NOT NULL
             AND (s."purchaseDate" - s."prevPurchaseDate") BETWEEN 1 AND COALESCE(s."churnThresholdDays", 90)
            THEN (s."purchaseDate" - s."prevPurchaseDate")::INTEGER
            ELSE NULL
        END AS "validGapDays",
        (
            s."prevPurchaseDate" IS NOT NULL
            AND (s."purchaseDate" - s."prevPurchaseDate") > COALESCE(s."churnThresholdDays", 90)
        ) AS "isReactivationDay"
    FROM "sequenced" AS s
),

"withValidSeq" AS (
    SELECT
        g.*,
        COUNT(g."validGapDays") OVER (
            PARTITION BY g."customerSk"
            ORDER BY g."purchaseDate"
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS "validGapSeq"
    FROM "withGaps" AS g
),

"validGapWindow" AS (
    SELECT
        v."customerSk",
        v."validGapSeq",
        ARRAY[
            v."validGapDays",
            LAG(v."validGapDays", 1) OVER (PARTITION BY v."customerSk" ORDER BY v."validGapSeq"),
            LAG(v."validGapDays", 2) OVER (PARTITION BY v."customerSk" ORDER BY v."validGapSeq"),
            LAG(v."validGapDays", 3) OVER (PARTITION BY v."customerSk" ORDER BY v."validGapSeq"),
            LAG(v."validGapDays", 4) OVER (PARTITION BY v."customerSk" ORDER BY v."validGapSeq"),
            LAG(v."validGapDays", 5) OVER (PARTITION BY v."customerSk" ORDER BY v."validGapSeq"),
            LAG(v."validGapDays", 6) OVER (PARTITION BY v."customerSk" ORDER BY v."validGapSeq"),
            LAG(v."validGapDays", 7) OVER (PARTITION BY v."customerSk" ORDER BY v."validGapSeq")
        ] AS "last8ValidGaps"
    FROM "withValidSeq" AS v
    WHERE v."validGapDays" IS NOT NULL
),

"validGapStats" AS (
    SELECT
        w."customerSk",
        w."validGapSeq",
        (SELECT COUNT(*)::INTEGER FROM UNNEST(w."last8ValidGaps") AS u(x) WHERE u.x IS NOT NULL) AS "validGapCount8",
        (SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY u.x)::NUMERIC(10, 2) FROM UNNEST(w."last8ValidGaps") AS u(x) WHERE u.x IS NOT NULL) AS "cadenceDays",
        (SELECT STDDEV_POP(u.x)::NUMERIC(10, 2) FROM UNNEST(w."last8ValidGaps") AS u(x) WHERE u.x IS NOT NULL) AS "gapStdDev8"
    FROM "validGapWindow" AS w
)

SELECT
    MD5(CONCAT(g."customerSk", '|', CAST(g."purchaseDate" AS VARCHAR))) AS "customerPurchaseDaySk",
    g."customerSk",
    g."purchaseDate",
    TO_CHAR(g."purchaseDate", 'YYYY-MM') AS "yearMonth",
    g."invoiceCount",
    g."dayNetSalesVnd",
    g."hasPreApiHistory",
    g."churnThresholdDays",
    g."purchaseDaySeq",
    g."prevPurchaseDate",
    g."gapDays",
    g."validGapDays",
    g."isReactivationDay",
    g."rolling7dPurchaseDays",
    g."rolling28dPurchaseDays",
    g."rolling90dPurchaseDays",
    COALESCE(vs."validGapCount8", 0) AS "validGapCount8",
    CASE WHEN g."purchaseDaySeq" >= 3 THEN vs."cadenceDays" ELSE NULL END AS "cadenceDays",
    CASE WHEN g."purchaseDaySeq" >= 3 THEN vs."gapStdDev8" ELSE NULL END AS "gapStdDev8",
    CASE
        WHEN g."purchaseDaySeq" < 3 OR vs."cadenceDays" IS NULL OR COALESCE(vs."validGapCount8", 0) < 2 THEN 'LOW'
        WHEN COALESCE(vs."validGapCount8", 0) >= 5 AND COALESCE(vs."gapStdDev8", 0) <= (vs."cadenceDays" * 0.5) THEN 'HIGH'
        WHEN COALESCE(vs."validGapCount8", 0) >= 3 AND COALESCE(vs."gapStdDev8", 0) <= (vs."cadenceDays" * 0.8) THEN 'MEDIUM'
        ELSE 'LOW'
    END AS "cadenceConfidence"
FROM "withValidSeq" AS g
LEFT JOIN "validGapStats" AS vs
    ON vs."customerSk" = g."customerSk"
   AND vs."validGapSeq" = g."validGapSeq"
