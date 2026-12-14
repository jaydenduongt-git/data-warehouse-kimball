SELECT
    MD5(CONCAT(CAST(ppb."priceBookId" AS VARCHAR), '|', CAST(ppb."productId" AS VARCHAR))) AS "productPriceBookSk",
    ppb."priceBookId",
    COALESCE(pb."priceBookSk", MD5('-1')) AS "priceBookSk",
    ppb."productId",
    COALESCE(p."productSk", MD5('-1')) AS "productSk",
    ppb."priceBookName",
    ppb."isActive",
    ppb."startAt",
    ppb."endAt",
    ppb."priceVnd",
    'VND' AS "currencyCode",
    ppb."updatedAt"
FROM {{ ref('stgProductPriceBooks') }} AS ppb
LEFT JOIN {{ ref('dimPriceBook') }} AS pb
    ON pb."priceBookId" = ppb."priceBookId"
LEFT JOIN {{ ref('dimProduct') }} AS p
    ON p."productId" = ppb."productId"
