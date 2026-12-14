-- Semantic view exposing daily inventory snapshot metrics with strict camelCase identifiers
SELECT
    f."inventorySnapshotSk",
    f."snapshotDateKey",
    f."productId",
    f."branchId",
    f."onHandQty",
    f."onOrderQty",
    f."reservedQty",
    f."unitCostVnd",
    f."inventoryValueVnd",
    f."currencyCode",
    f."snapshotDate"
FROM {{ ref('factInventoryDailySnapshot') }} AS f
