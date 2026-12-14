WITH "rankedPriceBooks" AS (
    SELECT
        pb."priceBookId"::BIGINT AS "priceBookId",
        pb."name"::TEXT AS "priceBookName",
        COALESCE(pb."isActive", TRUE) AS "isActive",
        COALESCE(pb."isGlobal", FALSE) AS "isGlobal",
        {{ toHcmTimestamptz('pb."startDate"') }} AS "startDate",
        {{ toHcmTimestamptz('pb."endDate"') }} AS "endDate",
        COALESCE(pb."forAllCusGroup", FALSE) AS "forAllCusGroup",
        COALESCE(pb."forAllUser", FALSE) AS "forAllUser",
        COALESCE(pb."isCurrent", TRUE) AS "isCurrent",
        {{ toHcmTimestamptz('pb."updatedDate"') }} AS "updatedDate",
        ROW_NUMBER() OVER (
            PARTITION BY pb."priceBookId"
            ORDER BY COALESCE(pb."isCurrent", FALSE) DESC, pb."updatedDate" DESC NULLS LAST, pb."skPricebook" DESC
        ) AS "rn"
    FROM {{ source('pmkDwRaw', 'priceBooks') }} AS pb
    WHERE pb."priceBookId" IS NOT NULL
)

SELECT
    "priceBookId",
    "priceBookName",
    "isActive",
    "isGlobal",
    "startDate",
    "endDate",
    "forAllCusGroup",
    "forAllUser",
    "isCurrent",
    "updatedDate"
FROM "rankedPriceBooks"
WHERE "rn" = 1
