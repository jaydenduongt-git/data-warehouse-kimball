WITH "baseProducts" AS (
    SELECT
        MD5(CAST("productId" AS VARCHAR)) AS "productSk",
        MD5(CONCAT(CAST("productId" AS VARCHAR), '|', COALESCE(CAST("sourceVersionId" AS VARCHAR), '0'))) AS "productVersionSk",
        "productId",
        "productCode",
        "barCode",
        "productName",
        "fullName",
        "categoryId",
        "categoryName",
        "tradeMarkId",
        "tradeMarkName",
        "unit",
        "masterUnitId",
        "masterProductId",
        "conversionValue",
        "basePriceVnd",
        "priceVnd",
        "priceAfterTaxVnd",
        "taxRateDirect",
        "allowsSale",
        "isActive",
        "hasVariants",
        "weight",
        "taxType",
        "minQuantity",
        "maxQuantity",
        "effectiveDate",
        "expirationDate",
        "isCurrent",
        "updatedDate",
        CURRENT_TIMESTAMP AS "loadedDate"
    FROM {{ ref('stgProducts') }}
),

"unknownProduct" AS (
    SELECT
        MD5('-1') AS "productSk",
        MD5('-1|0') AS "productVersionSk",
        CAST(-1 AS BIGINT) AS "productId",
        CAST('UNKNOWN' AS VARCHAR) AS "productCode",
        CAST(NULL AS VARCHAR) AS "barCode",
        CAST('Unknown Product' AS VARCHAR) AS "productName",
        CAST('Unknown Product' AS VARCHAR) AS "fullName",
        CAST(-1 AS BIGINT) AS "categoryId",
        CAST('Uncategorized' AS VARCHAR) AS "categoryName",
        CAST(NULL AS BIGINT) AS "tradeMarkId",
        CAST('Unbranded' AS VARCHAR) AS "tradeMarkName",
        CAST('Unit' AS VARCHAR) AS "unit",
        CAST(NULL AS BIGINT) AS "masterUnitId",
        CAST(NULL AS BIGINT) AS "masterProductId",
        CAST(1 AS NUMERIC(18, 4)) AS "conversionValue",
        CAST(0 AS NUMERIC(18, 2)) AS "basePriceVnd",
        CAST(0 AS NUMERIC(18, 2)) AS "priceVnd",
        CAST(0 AS NUMERIC(18, 2)) AS "priceAfterTaxVnd",
        CAST(0 AS NUMERIC(8, 4)) AS "taxRateDirect",
        FALSE AS "allowsSale",
        FALSE AS "isActive",
        FALSE AS "hasVariants",
        CAST(NULL AS NUMERIC(12, 3)) AS "weight",
        CAST(NULL AS VARCHAR) AS "taxType",
        CAST(NULL AS NUMERIC(18, 4)) AS "minQuantity",
        CAST(NULL AS NUMERIC(18, 4)) AS "maxQuantity",
        CAST(NULL AS TIMESTAMPTZ) AS "effectiveDate",
        CAST(NULL AS TIMESTAMPTZ) AS "expirationDate",
        TRUE AS "isCurrent",
        CURRENT_TIMESTAMP AS "updatedDate",
        CURRENT_TIMESTAMP AS "loadedDate"
    WHERE NOT EXISTS (
        SELECT 1 FROM "baseProducts" AS p WHERE p."productId" = -1
    )
)

SELECT * FROM "baseProducts"
UNION ALL
SELECT * FROM "unknownProduct"
