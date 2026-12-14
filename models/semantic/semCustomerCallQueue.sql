WITH "latestMonth" AS (
    SELECT MAX("yearMonth") AS "yearMonth"
    FROM {{ ref('factCustomerMonthly') }}
),

"dueSkusRanked" AS (
    SELECT
        s."customerSk",
        s."canonicalProductCode",
        s."canonicalProductName",
        s."baseUnit",
        s."suggestedReorderQtyBase",
        s."skuReminderStatus",
        ROW_NUMBER() OVER (
            PARTITION BY s."customerSk"
            ORDER BY
                CASE s."skuReminderStatus"
                    WHEN 'CALL_NOW' THEN 1
                    WHEN 'DUE' THEN 2
                    WHEN 'LAPSED' THEN 3
                    ELSE 4
                END,
                s."skuReminderDate" ASC NULLS LAST,
                s."suggestedReorderQtyBase" DESC NULLS LAST,
                s."canonicalProductCode" ASC
        ) AS "skuRank"
    FROM {{ ref('factCustomerSkuCadenceMonthly') }} AS s
    INNER JOIN "latestMonth" AS lm
        ON lm."yearMonth" = s."yearMonth"
    WHERE s."skuReminderStatus" IN ('CALL_NOW', 'DUE')
),

"top3Skus" AS (
    SELECT
        r."customerSk",
        STRING_AGG(
            r."canonicalProductName"
            || ' ('
            || CAST(ROUND(COALESCE(r."suggestedReorderQtyBase", 0), 1) AS VARCHAR)
            || ' '
            || COALESCE(r."baseUnit", 'unit')
            || ')',
            '; '
            ORDER BY r."skuRank"
        ) AS "top3DueSkus",
        STRING_AGG(
            r."canonicalProductCode",
            ', '
            ORDER BY r."skuRank"
        ) AS "top3DueSkuCodes"
    FROM "dueSkusRanked" AS r
    WHERE r."skuRank" <= 3
    GROUP BY r."customerSk"
),

"queueBase" AS (
    SELECT
        f."customerSk",
        c."customerCode",
        c."customerName",
        c."maskedPhone",
        COALESCE(b."branchName", 'Unknown Branch') AS "branchName",
        c."customerType",
        c."customerGroupName",
        f."lifecycleSegment",
        f."lifecycleState",
        f."purchaseFrequencyLabel",
        f."cadenceDays",
        f."cadenceConfidence",
        f."lastPurchaseDate",
        f."nextExpectedPurchaseDate",
        f."callReminderDate",
        f."daysOverdue",
        f."callReminderStatus",
        f."lifetimeNetRevenueVnd",
        f."dueSkuCount",
        f."overdueSkuCount",
        f."earliestSkuReminderDate",
        f."nextExpectedSkuDate",
        t."top3DueSkus",
        t."top3DueSkuCodes",
        COALESCE(c."customerOwedVnd", 0) AS "currentCustomerOwedVnd",
        COALESCE(c."debtDays", 0) AS "debtDays",
        (
            COALESCE(c."debtDays", 0) > 30
            AND COALESCE(c."customerOwedVnd", 0) > 0
        ) AS "creditReviewRequired",
        f."asOfDate",
        CURRENT_TIMESTAMP AS "lastLoadedAt"
    FROM {{ ref('factCustomerMonthly') }} AS f
    INNER JOIN "latestMonth" AS lm
        ON lm."yearMonth" = f."yearMonth"
    LEFT JOIN {{ ref('dimCustomer') }} AS c
        ON c."customerSk" = f."customerSk"
    LEFT JOIN {{ ref('dimBranch') }} AS b
        ON b."branchId" = c."branchId"
    LEFT JOIN "top3Skus" AS t
        ON t."customerSk" = f."customerSk"
    WHERE f."callReminderStatus" IN ('CALL_NOW', 'DUE')
       OR (f."callReminderStatus" = 'LAPSED' AND COALESCE(f."daysSinceLastOrder", 0) <= 365)
       OR COALESCE(f."overdueSkuCount", 0) > 0
       OR COALESCE(f."dueSkuCount", 0) > 0
       OR (COALESCE(c."debtDays", 0) > 30 AND COALESCE(c."customerOwedVnd", 0) > 0)
)

SELECT
    q."customerSk",
    q."customerCode",
    q."customerName",
    q."maskedPhone",
    q."branchName",
    q."customerType",
    q."customerGroupName",
    q."lifecycleSegment",
    q."lifecycleState",
    q."purchaseFrequencyLabel",
    q."cadenceDays",
    q."cadenceConfidence",
    q."lastPurchaseDate",
    q."nextExpectedPurchaseDate",
    q."callReminderDate",
    q."daysOverdue",
    q."callReminderStatus",
    q."lifetimeNetRevenueVnd",
    q."dueSkuCount",
    q."overdueSkuCount",
    q."earliestSkuReminderDate",
    q."nextExpectedSkuDate",
    q."top3DueSkus",
    q."top3DueSkuCodes",
    q."currentCustomerOwedVnd",
    q."debtDays",
    q."creditReviewRequired",
    CASE
        WHEN q."creditReviewRequired" THEN 'P1'
        WHEN q."callReminderStatus" = 'CALL_NOW'
         AND (
             q."cadenceConfidence" = 'HIGH'
             OR COALESCE(q."overdueSkuCount", 0) > 0
             OR COALESCE(q."lifetimeNetRevenueVnd", 0) >= 50000000
         ) THEN 'P1'
        WHEN q."callReminderStatus" IN ('CALL_NOW', 'DUE')
          OR COALESCE(q."overdueSkuCount", 0) > 0
          OR COALESCE(q."dueSkuCount", 0) > 0 THEN 'P2'
        ELSE 'P3'
    END AS "callPriority",
    CASE
        WHEN q."creditReviewRequired" THEN 'CREDIT_REVIEW'
        WHEN q."callReminderStatus" = 'LAPSED' THEN 'WIN_BACK'
        WHEN q."callReminderStatus" IN ('CALL_NOW', 'DUE') THEN 'REORDER_REMINDER'
        WHEN COALESCE(q."overdueSkuCount", 0) > 0 OR COALESCE(q."dueSkuCount", 0) > 0 THEN 'SKU_REPLENISHMENT'
        ELSE 'MANUAL_REVIEW'
    END AS "recommendedAction",
    CASE
        WHEN q."creditReviewRequired"
        THEN 'Debt ' || CAST(q."debtDays" AS VARCHAR) || 'd (>30d); status=' || q."callReminderStatus"
        WHEN q."callReminderStatus" = 'CALL_NOW'
        THEN 'Overdue ' || CAST(COALESCE(q."daysOverdue", 0) AS VARCHAR) || 'd past reminder; ' || CAST(COALESCE(q."overdueSkuCount", 0) AS VARCHAR) || ' overdue SKUs'
        WHEN q."callReminderStatus" = 'DUE'
        THEN 'Within grace window; ' || CAST(COALESCE(q."dueSkuCount", 0) AS VARCHAR) || ' due SKUs'
        WHEN q."callReminderStatus" = 'LAPSED'
        THEN 'Lapsed customer win-back (' || CAST(COALESCE(q."daysOverdue", 0) AS VARCHAR) || 'd overdue)'
        ELSE 'SKU replenishment due (' || CAST(COALESCE(q."dueSkuCount", 0) AS VARCHAR) || ' due SKUs)'
    END AS "recommendationReason",
    q."asOfDate",
    q."lastLoadedAt"
FROM "queueBase" AS q
