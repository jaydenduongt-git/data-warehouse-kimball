SELECT
    MD5(CAST("unitId" AS VARCHAR)) AS "productUnitSk",
    "unitId",
    "productId",
    "unitCode",
    "unitProductName",
    "unitName",
    "conversionValue",
    "basePriceVnd",
    "priceVnd",
    "updatedDate"
FROM {{ ref('stgProductUnits') }}
