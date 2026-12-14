SELECT
    MD5(CONCAT(CAST(d."preOrderId" AS VARCHAR), '|', CAST(d."preOrderDetailId" AS VARCHAR))) AS "preOrderLineSk",
    d."preOrderId",
    d."preOrderDetailId",
    h."preOrderCode",
    h."orderDate",
    h."orderDateKey",
    COALESCE(b."branchSk", MD5('-1')) AS "branchSk",
    COALESCE(h."branchId", -1) AS "branchId",
    COALESCE(c."customerSk", CASE WHEN h."customerCode" = 'WALKIN' THEN MD5('WALKIN') ELSE MD5('-1') END) AS "customerSk",
    COALESCE(p."productSk", MD5('-1')) AS "productSk",
    COALESCE(d."productId", -1) AS "productId",
    COALESCE(u."userSk", MD5('-1')) AS "userSk",
    h."priceBookId",
    h."statusCode",
    h."statusLabel",
    h."usingCod",
    d."quantity",
    d."unitPriceVnd",
    d."discountVnd",
    d."subTotalVnd",
    'VND' AS "currencyCode",
    d."updatedDate"
FROM {{ ref('stgPreOrderDetails') }} AS d
INNER JOIN {{ ref('stgPreOrders') }} AS h
    ON h."preOrderId" = d."preOrderId"
LEFT JOIN {{ ref('dimBranch') }} AS b
    ON b."branchId" = h."branchId"
LEFT JOIN {{ ref('dimCustomer') }} AS c
    ON c."customerCode" = h."customerCode"
LEFT JOIN {{ ref('dimProduct') }} AS p
    ON p."productId" = d."productId"
LEFT JOIN {{ ref('dimUser') }} AS u
    ON u."userId" = h."soldByUserId"
