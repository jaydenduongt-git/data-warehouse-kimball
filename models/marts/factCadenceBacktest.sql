WITH "orderedDays" AS (
    SELECT
        d."customerSk",
        d."purchaseDate",
        TO_CHAR(d."purchaseDate", 'YYYY-MM') AS "evalYearMonth",
        d."churnThresholdDays",
        d."purchaseDaySeq",
        d."rolling28dPurchaseDays",
        d."validGapCount8",
        d."cadenceDays" AS "med8CadenceDays",
        d."gapStdDev8",
        d."cadenceConfidence",
        LEAD(d."purchaseDate") OVER (
            PARTITION BY d."customerSk"
            ORDER BY d."purchaseDate"
        ) AS "nextActualPurchaseDate"
    FROM {{ ref('intCustomerPurchaseDays') }} AS d
),

"eligibleCycles" AS (
    SELECT
        MD5(o."customerSk" || '|' || CAST(o."purchaseDate" AS VARCHAR)) AS "cadenceBacktestSk",
        o."customerSk",
        o."purchaseDate",
        o."evalYearMonth",
        o."nextActualPurchaseDate",
        CAST((o."nextActualPurchaseDate" - o."purchaseDate") AS INTEGER) AS "actualGapDays",
        o."churnThresholdDays",
        o."purchaseDaySeq",
        o."rolling28dPurchaseDays",
        o."validGapCount8",
        o."med8CadenceDays",
        CASE
            WHEN o."rolling28dPurchaseDays" >= 1
            THEN ROUND(CAST(28.0 / o."rolling28dPurchaseDays" AS NUMERIC), 2)
            ELSE NULL
        END AS "roll28CadenceDays",
        CASE
            WHEN o."rolling28dPurchaseDays" >= 4
            THEN ROUND(CAST(28.0 / o."rolling28dPurchaseDays" AS NUMERIC), 2)
            ELSE o."med8CadenceDays"
        END AS "hybridCadenceDays",
        COALESCE(o."cadenceConfidence", 'LOW') AS "cadenceConfidence"
    FROM "orderedDays" AS o
    WHERE o."purchaseDaySeq" >= 3
      AND o."nextActualPurchaseDate" IS NOT NULL
      AND (o."nextActualPurchaseDate" - o."purchaseDate") BETWEEN 1 AND COALESCE(o."churnThresholdDays", 90)
)

SELECT
    e."cadenceBacktestSk",
    e."customerSk",
    e."purchaseDate",
    e."evalYearMonth",
    e."nextActualPurchaseDate",
    e."actualGapDays",
    e."churnThresholdDays",
    e."purchaseDaySeq",
    e."rolling28dPurchaseDays",
    e."validGapCount8",
    e."cadenceConfidence",
    e."med8CadenceDays",
    e."roll28CadenceDays",
    e."hybridCadenceDays",
    CASE
        WHEN e."med8CadenceDays" IS NOT NULL
        THEN ABS(e."actualGapDays" - CEIL(e."med8CadenceDays"))
        ELSE NULL
    END AS "absErrorMed8Days",
    CASE
        WHEN e."roll28CadenceDays" IS NOT NULL
        THEN ABS(e."actualGapDays" - CEIL(e."roll28CadenceDays"))
        ELSE NULL
    END AS "absErrorRoll28Days",
    CASE
        WHEN e."hybridCadenceDays" IS NOT NULL
        THEN ABS(e."actualGapDays" - CEIL(e."hybridCadenceDays"))
        ELSE NULL
    END AS "absErrorHybridDays",
    CASE
        WHEN e."med8CadenceDays" IS NOT NULL
         AND ABS(e."actualGapDays" - CEIL(e."med8CadenceDays")) <= 2
        THEN TRUE
        ELSE FALSE
    END AS "isWithin2dMed8",
    CASE
        WHEN e."roll28CadenceDays" IS NOT NULL
         AND ABS(e."actualGapDays" - CEIL(e."roll28CadenceDays")) <= 2
        THEN TRUE
        ELSE FALSE
    END AS "isWithin2dRoll28",
    CASE
        WHEN e."hybridCadenceDays" IS NOT NULL
         AND ABS(e."actualGapDays" - CEIL(e."hybridCadenceDays")) <= 2
        THEN TRUE
        ELSE FALSE
    END AS "isWithin2dHybrid",
    CASE
        WHEN e."med8CadenceDays" IS NOT NULL
         AND e."actualGapDays" > (CEIL(e."med8CadenceDays") + GREATEST(1, ROUND(e."med8CadenceDays" * 0.25)))
        THEN TRUE
        ELSE FALSE
    END AS "isEarlyReminderMed8",
    CASE
        WHEN e."med8CadenceDays" IS NOT NULL
         AND e."actualGapDays" < CEIL(e."med8CadenceDays")
        THEN TRUE
        ELSE FALSE
    END AS "isLateReminderMed8"
FROM "eligibleCycles" AS e
