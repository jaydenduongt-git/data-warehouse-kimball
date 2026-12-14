SELECT
    MD5(CAST("priceBookId" AS VARCHAR)) AS "priceBookSk",
    "priceBookId",
    "priceBookName",
    "isActive",
    "isGlobal",
    "startAt",
    "endAt",
    "forAllCusGroup",
    "forAllUser",
    "isCurrent",
    "updatedAt",
    CURRENT_TIMESTAMP AS "loadedAt"
FROM {{ ref('stgPriceBooks') }}
