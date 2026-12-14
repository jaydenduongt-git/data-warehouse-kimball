SELECT
    "productId",
    "materialId",
    "materialCode",
    "materialName",
    "quantity" AS "bomQuantity",
    "materialPriceVnd",
    "basePriceVnd",
    "priceVnd",
    "updatedAt"
FROM {{ ref('stgProductFormulas') }}
