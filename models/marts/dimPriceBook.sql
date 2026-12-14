SELECT
    MD5(CAST("priceBookId" AS VARCHAR)) AS "priceBookSk",
    "priceBookId",
    "priceBookName",
    "isActive",
    "isGlobal",
    "startDate",
    "endDate",
    "forAllCusGroup",
    "forAllUser",
    "isCurrent",
    "updatedDate",
    CURRENT_TIMESTAMP AS "loadedDate"
FROM {{ ref('stgPriceBooks') }}
