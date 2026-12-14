SELECT
    MD5(
        COALESCE(b."evalYearMonth", '')
        || '|' || COALESCE(c."customerType", 'Unknown')
        || '|' || COALESCE(b."cadenceConfidence", 'LOW')
    ) AS "backtestSummarySk",
    b."evalYearMonth",
    COALESCE(c."customerType", 'Unknown') AS "customerType",
    b."cadenceConfidence",
    COUNT(*) AS "completedCycles",
    COUNT(b."med8CadenceDays") AS "med8CoverageCount",
    ROUND(AVG(b."absErrorMed8Days"), 2) AS "med8MaeDays",
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY b."absErrorMed8Days") AS NUMERIC), 2) AS "med8MedAeDays",
    ROUND(SUM(CASE WHEN b."isWithin2dMed8" THEN 1.0 ELSE 0.0 END) / NULLIF(COUNT(b."med8CadenceDays"), 0), 4) AS "med8Within2dRate",
    COUNT(b."roll28CadenceDays") AS "roll28CoverageCount",
    ROUND(AVG(b."absErrorRoll28Days"), 2) AS "roll28MaeDays",
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY b."absErrorRoll28Days") AS NUMERIC), 2) AS "roll28MedAeDays",
    ROUND(SUM(CASE WHEN b."isWithin2dRoll28" THEN 1.0 ELSE 0.0 END) / NULLIF(COUNT(b."roll28CadenceDays"), 0), 4) AS "roll28Within2dRate",
    COUNT(b."hybridCadenceDays") AS "hybridCoverageCount",
    ROUND(AVG(b."absErrorHybridDays"), 2) AS "hybridMaeDays",
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY b."absErrorHybridDays") AS NUMERIC), 2) AS "hybridMedAeDays",
    ROUND(SUM(CASE WHEN b."isWithin2dHybrid" THEN 1.0 ELSE 0.0 END) / NULLIF(COUNT(b."hybridCadenceDays"), 0), 4) AS "hybridWithin2dRate",
    ROUND(SUM(CASE WHEN b."isEarlyReminderMed8" THEN 1.0 ELSE 0.0 END) / NULLIF(COUNT(b."med8CadenceDays"), 0), 4) AS "med8EarlyReminderRate",
    ROUND(SUM(CASE WHEN b."isLateReminderMed8" THEN 1.0 ELSE 0.0 END) / NULLIF(COUNT(b."med8CadenceDays"), 0), 4) AS "med8LateReminderRate"
FROM {{ ref('factCadenceBacktest') }} AS b
LEFT JOIN {{ ref('dimCustomer') }} AS c
    ON c."customerSk" = b."customerSk"
GROUP BY
    b."evalYearMonth",
    COALESCE(c."customerType", 'Unknown'),
    b."cadenceConfidence"
