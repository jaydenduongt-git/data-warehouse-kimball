SELECT
    f."productPriceBookSk",
    f."priceBookId",
    f."priceBookName",
    f."productId",
    p."productCode",
    p."productName",
    p."categoryName",
    f."isActive",
    f."startDate",
    f."endDate",
    f."priceVnd",
    f."currencyCode"
FROM {{ ref('factProductPriceBooks') }} AS f
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productSk" = f."productSk"
