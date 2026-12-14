WITH "cohortBase" AS (
    SELECT
        "cohortYearMonth",
        "lifecycleSegment",
        "hasPreApiHistory",
        COUNT(DISTINCT "customerSk") AS "cohortCustomers"
    FROM {{ ref('factCustomerMonthly') }}
    WHERE "monthsSinceAcquisition" = 0
    GROUP BY "cohortYearMonth", "lifecycleSegment", "hasPreApiHistory"
)

SELECT
    MD5(CONCAT(
        m."cohortYearMonth", '|',
        m."lifecycleSegment", '|',
        CAST(m."hasPreApiHistory" AS VARCHAR), '|',
        CAST(m."monthsSinceAcquisition" AS VARCHAR)
    )) AS "cohortRetentionSk",
    m."cohortYearMonth",
    m."lifecycleSegment",
    m."hasPreApiHistory",
    m."monthsSinceAcquisition",
    m."yearMonth",
    cb."cohortCustomers",
    COUNT(DISTINCT CASE WHEN m."monthOrderCount" > 0 THEN m."customerSk" END) AS "activeCustomers",
    COUNT(DISTINCT CASE WHEN m."lifetimeOrderCount" >= 2 AND m."monthOrderCount" > 0 THEN m."customerSk" END) AS "repeatCustomers",
    COUNT(DISTINCT CASE WHEN m."lifecycleState" = 'REACTIVATED' THEN m."customerSk" END) AS "reactivatedCustomers",
    CAST(
        CASE
            WHEN cb."cohortCustomers" > 0
            THEN ROUND(
                (COUNT(DISTINCT CASE WHEN m."monthOrderCount" > 0 THEN m."customerSk" END) * 100.0) / cb."cohortCustomers",
                2
            )
            ELSE 0
        END
    AS NUMERIC(8, 2)) AS "retentionRatePct",
    SUM(m."monthNetRevenueVnd") AS "cohortMonthNetRevenueVnd"
FROM {{ ref('factCustomerMonthly') }} AS m
INNER JOIN "cohortBase" AS cb
    ON cb."cohortYearMonth" = m."cohortYearMonth"
   AND cb."lifecycleSegment" = m."lifecycleSegment"
   AND cb."hasPreApiHistory" = m."hasPreApiHistory"
GROUP BY
    m."cohortYearMonth",
    m."lifecycleSegment",
    m."hasPreApiHistory",
    m."monthsSinceAcquisition",
    m."yearMonth",
    cb."cohortCustomers"
