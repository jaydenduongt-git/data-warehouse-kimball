SELECT
    "productId",
    "materialId",
    "materialCode",
    "materialName",
    "quantity" AS "bomQuantity",
    "materialPriceVnd",
    "basePriceVnd",
    "priceVnd",
    "updatedDate"
FROM {{ ref('stgProductFormulas') }}
