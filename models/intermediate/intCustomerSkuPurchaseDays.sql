{{ config(materialized='table') }}

WITH "hcmToday" AS (
    SELECT CAST((CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE) AS "todayDate"
),

"canonicalProducts" AS (
    SELECT
        p."productId",
        p."productSk",
        COALESCE(mp."productSk", p."productSk") AS "canonicalProductSk",
        COALESCE(mp."productCode", p."productCode") AS "canonicalProductCode",
        COALESCE(mp."productName", p."productName") AS "canonicalProductName",
        COALESCE(mp."unit", p."unit", 'unit') AS "baseUnit",
        CASE
            WHEN COALESCE(p."conversionValue", 1) > 0 THEN p."conversionValue"
            ELSE 1
        END::NUMERIC(18, 4) AS "safeConversionValue"
    FROM {{ ref('dimProduct') }} AS p
    LEFT JOIN {{ ref('dimProduct') }} AS mp
        ON mp."productId" = p."masterProductId"
),

"dailySku" AS (
    SELECT
        f."customerSk",
        COALESCE(cp."canonicalProductSk", MD5('-1')) AS "canonicalProductSk",
        MAX(COALESCE(cp."canonicalProductCode", 'UNKNOWN')) AS "canonicalProductCode",
        MAX(COALESCE(cp."canonicalProductName", 'Unknown Product')) AS "canonicalProductName",
        MAX(COALESCE(cp."baseUnit", 'unit')) AS "baseUnit",
        CAST((f."eventDate" AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE) AS "purchaseDate",
        COUNT(DISTINCT f."invoiceId") AS "skuOrderCount",
        SUM(f."quantity" * COALESCE(cp."safeConversionValue", 1))::NUMERIC(18, 4) AS "quantityBase",
        SUM(f."netSalesAmount")::NUMERIC(18, 2) AS "skuNetSalesVnd"
    FROM {{ ref('factSalesLines') }} AS f
    CROSS JOIN "hcmToday" AS t
    LEFT JOIN "canonicalProducts" AS cp
        ON cp."productId" = f."productId"
    WHERE f."statusCode" = 1
      AND f."isQuantityRecognized" = TRUE
      AND f."reportingStatus" = 'included'
      AND f."customerSk" NOT IN (MD5('-1'), MD5('WALKIN'))
      AND f."quantity" > 0
      AND CAST((f."eventDate" AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE) <= t."todayDate"
    GROUP BY
        f."customerSk",
        COALESCE(cp."canonicalProductSk", MD5('-1')),
        CAST((f."eventDate" AT TIME ZONE 'Asia/Ho_Chi_Minh') AS DATE)
),

"sequenced" AS (
    SELECT
        d.*,
        ROW_NUMBER() OVER (
            PARTITION BY d."customerSk", d."canonicalProductSk"
            ORDER BY d."purchaseDate"
        ) AS "skuPurchaseDaySeq",
        LAG(d."purchaseDate") OVER (
            PARTITION BY d."customerSk", d."canonicalProductSk"
            ORDER BY d."purchaseDate"
        ) AS "prevSkuPurchaseDate",
        LAG(d."quantityBase") OVER (
            PARTITION BY d."customerSk", d."canonicalProductSk"
            ORDER BY d."purchaseDate"
        ) AS "prevSkuQtyBase"
    FROM "dailySku" AS d
),

"withCycles" AS (
    SELECT
        s.*,
        CASE
            WHEN s."prevSkuPurchaseDate" IS NOT NULL
             AND (s."purchaseDate" - s."prevSkuPurchaseDate") BETWEEN 1 AND 180
            THEN (s."purchaseDate" - s."prevSkuPurchaseDate")::INTEGER
            ELSE NULL
        END AS "validSkuGapDays",
        CASE
            WHEN s."prevSkuPurchaseDate" IS NOT NULL
             AND (s."purchaseDate" - s."prevSkuPurchaseDate") BETWEEN 1 AND 180
             AND s."prevSkuQtyBase" > 0
            THEN (s."prevSkuQtyBase" / (s."purchaseDate" - s."prevSkuPurchaseDate")::NUMERIC)::NUMERIC(18, 4)
            ELSE NULL
        END AS "cycleDailyUsage"
    FROM "sequenced" AS s
),

"withValidSeq" AS (
    SELECT
        w.*,
        COUNT(w."validSkuGapDays") OVER (
            PARTITION BY w."customerSk", w."canonicalProductSk"
            ORDER BY w."purchaseDate"
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS "validSkuSeq"
    FROM "withCycles" AS w
),

"validSkuWindow" AS (
    SELECT
        v."customerSk",
        v."canonicalProductSk",
        v."validSkuSeq",
        ARRAY[
            v."validSkuGapDays",
            LAG(v."validSkuGapDays", 1) OVER (PARTITION BY v."customerSk", v."canonicalProductSk" ORDER BY v."validSkuSeq"),
            LAG(v."validSkuGapDays", 2) OVER (PARTITION BY v."customerSk", v."canonicalProductSk" ORDER BY v."validSkuSeq"),
            LAG(v."validSkuGapDays", 3) OVER (PARTITION BY v."customerSk", v."canonicalProductSk" ORDER BY v."validSkuSeq"),
            LAG(v."validSkuGapDays", 4) OVER (PARTITION BY v."customerSk", v."canonicalProductSk" ORDER BY v."validSkuSeq"),
            LAG(v."validSkuGapDays", 5) OVER (PARTITION BY v."customerSk", v."canonicalProductSk" ORDER BY v."validSkuSeq")
        ] AS "last6Gaps",
        ARRAY[
            v."cycleDailyUsage",
            LAG(v."cycleDailyUsage", 1) OVER (PARTITION BY v."customerSk", v."canonicalProductSk" ORDER BY v."validSkuSeq"),
            LAG(v."cycleDailyUsage", 2) OVER (PARTITION BY v."customerSk", v."canonicalProductSk" ORDER BY v."validSkuSeq"),
            LAG(v."cycleDailyUsage", 3) OVER (PARTITION BY v."customerSk", v."canonicalProductSk" ORDER BY v."validSkuSeq"),
            LAG(v."cycleDailyUsage", 4) OVER (PARTITION BY v."customerSk", v."canonicalProductSk" ORDER BY v."validSkuSeq"),
            LAG(v."cycleDailyUsage", 5) OVER (PARTITION BY v."customerSk", v."canonicalProductSk" ORDER BY v."validSkuSeq")
        ] AS "last6Usages"
    FROM "withValidSeq" AS v
    WHERE v."validSkuGapDays" IS NOT NULL
),

"validSkuStats" AS (
    SELECT
        w."customerSk",
        w."canonicalProductSk",
        w."validSkuSeq",
        (SELECT COUNT(*)::INTEGER FROM UNNEST(w."last6Gaps") AS u(x) WHERE u.x IS NOT NULL) AS "validSkuGapCount",
        (SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY u.x)::NUMERIC(10, 2) FROM UNNEST(w."last6Gaps") AS u(x) WHERE u.x IS NOT NULL) AS "skuCadenceDays",
        (SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY u.x)::NUMERIC(18, 4) FROM UNNEST(w."last6Usages") AS u(x) WHERE u.x IS NOT NULL) AS "estimatedDailyUsage"
    FROM "validSkuWindow" AS w
)

SELECT
    MD5(CONCAT(r."customerSk", '|', r."canonicalProductSk", '|', CAST(r."purchaseDate" AS VARCHAR))) AS "customerSkuPurchaseDaySk",
    r."customerSk",
    r."canonicalProductSk",
    r."canonicalProductCode",
    r."canonicalProductName",
    r."baseUnit",
    r."purchaseDate",
    TO_CHAR(r."purchaseDate", 'YYYY-MM') AS "yearMonth",
    r."skuOrderCount",
    r."quantityBase",
    r."skuNetSalesVnd",
    r."skuPurchaseDaySeq",
    r."validSkuGapDays",
    r."cycleDailyUsage",
    COALESCE(vs."validSkuGapCount", 0) AS "validSkuGapCount",
    CASE WHEN r."skuPurchaseDaySeq" >= 3 THEN vs."skuCadenceDays" ELSE NULL END AS "skuCadenceDays",
    CASE WHEN r."skuPurchaseDaySeq" >= 3 THEN vs."estimatedDailyUsage" ELSE NULL END AS "estimatedDailyUsage"
FROM "withValidSeq" AS r
LEFT JOIN "validSkuStats" AS vs
    ON vs."customerSk" = r."customerSk"
   AND vs."canonicalProductSk" = r."canonicalProductSk"
   AND vs."validSkuSeq" = r."validSkuSeq"
