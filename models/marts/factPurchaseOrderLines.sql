SELECT
    MD5(CONCAT(CAST(d."purchaseOrderId" AS VARCHAR), '|', CAST(d."purchaseOrderDetailId" AS VARCHAR))) AS "purchaseOrderLineSk",
    d."purchaseOrderId",
    d."purchaseOrderDetailId",
    h."purchaseOrderCode",
    h."purchaseDate",
    h."purchaseDateKey",
    COALESCE(b."branchSk", MD5('-1')) AS "branchSk",
    COALESCE(h."branchId", -1) AS "branchId",
    COALESCE(p."productSk", MD5('-1')) AS "productSk",
    COALESCE(d."productId", -1) AS "productId",
    COALESCE(u."userSk", MD5('-1')) AS "userSk",
    h."supplierId",
    h."supplierCode",
    h."supplierName",
    h."statusId",
    d."batchId",
    d."batchName",
    d."expireDate",
    d."quantity",
    d."unitPriceVnd",
    d."grossLineVnd",
    'VND' AS "currencyCode",
    d."updatedDate"
FROM {{ ref('stgPurchaseOrderDetails') }} AS d
INNER JOIN {{ ref('stgPurchaseOrders') }} AS h
    ON h."purchaseOrderId" = d."purchaseOrderId"
LEFT JOIN {{ ref('dimBranch') }} AS b
    ON b."branchId" = h."branchId"
LEFT JOIN {{ ref('dimProduct') }} AS p
    ON p."productId" = d."productId"
LEFT JOIN {{ ref('dimUser') }} AS u
    ON u."userId" = h."purchaseByUserId"
