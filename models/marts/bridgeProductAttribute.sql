SELECT
    MD5(CONCAT(CAST("productId" AS VARCHAR), '|', "attributeName")) AS "productAttributeSk",
    "productId",
    "attributeName",
    "attributeValue",
    "updatedAt"
FROM {{ ref('stgProductAttributes') }}
