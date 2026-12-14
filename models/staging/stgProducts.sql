WITH "rankedProducts" AS (
    SELECT
        p."id"::BIGINT AS "productId",
        p."product_sk"::BIGINT AS "sourceVersionId",
        COALESCE(NULLIF(TRIM(p."code"), ''), 'PRD-' || p."id"::TEXT) AS "productCode",
        NULLIF(TRIM(p."barCode"), '')::TEXT AS "barCode",
        p."name"::TEXT AS "productName",
        p."fullName"::TEXT AS "fullName",
        p."categoryId"::BIGINT AS "categoryId",
        COALESCE(c."categoryName", p."categoryName", 'Uncategorized')::TEXT AS "categoryName",
        p."tradeMarkId"::BIGINT AS "tradeMarkId",
        COALESCE(p."tradeMarkName", 'Unbranded')::TEXT AS "tradeMarkName",
        COALESCE(NULLIF(TRIM(p."unit"), ''), 'Unit')::TEXT AS "unit",
        p."masterUnitId"::BIGINT AS "masterUnitId",
        p."masterProductId"::BIGINT AS "masterProductId",
        COALESCE(p."conversionValue", 1)::NUMERIC(18, 4) AS "conversionValue",
        COALESCE(p."basePrice", 0)::NUMERIC(18, 2) AS "basePriceVnd",
        COALESCE(p."price", 0)::NUMERIC(18, 2) AS "priceVnd",
        COALESCE(p."priceAfterTax", 0)::NUMERIC(18, 2) AS "priceAfterTaxVnd",
        COALESCE(p."taxRateDirect", 0)::NUMERIC(8, 4) AS "taxRateDirect",
        COALESCE(p."allowsSale", TRUE) AS "allowsSale",
        COALESCE(p."isActive", TRUE) AS "isActive",
        COALESCE(p."hasVariants", FALSE) AS "hasVariants",
        p."weight"::NUMERIC(12, 3) AS "weight",
        p."taxType"::TEXT AS "taxType",
        p."minQuantity"::NUMERIC(18, 4) AS "minQuantity",
        p."maxQuantity"::NUMERIC(18, 4) AS "maxQuantity",
        {{ toHcmTimestamptz('p."effective_date"') }} AS "effectiveDate",
        {{ toHcmTimestamptz('p."expiration_date"') }} AS "expirationDate",
        COALESCE(p."is_current", TRUE) AS "isCurrent",
        {{ toHcmTimestamptz('COALESCE(p."modifiedDate", p."updatedDate", p."createdDate")') }} AS "updatedDate",
        ROW_NUMBER() OVER (
            PARTITION BY p."id"
            ORDER BY COALESCE(p."is_current", FALSE) DESC, p."updatedDate" DESC NULLS LAST, p."product_sk" DESC
        ) AS "rn"
    FROM {{ source('pmkDwRaw', 'products') }} AS p
    LEFT JOIN {{ source('pmkDwRaw', 'categories') }} AS c
        ON c."categoryId" = p."categoryId"
    WHERE p."id" IS NOT NULL
)

SELECT
    "productId",
    "sourceVersionId",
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
    "updatedDate"
FROM "rankedProducts"
WHERE "rn" = 1
