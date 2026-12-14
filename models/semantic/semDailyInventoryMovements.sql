SELECT
    d."fullDate" AS "movementDate",
    d."yearMonth",
    d."dayOfMonth",
    m."branchId",
    COALESCE(b."branchName", 'Unknown Branch') AS "branchName",
    SUM(CASE WHEN m."movementType" = 'PURCHASE' THEN m."qtyIn" ELSE 0 END) AS "purchasesInQty",
    SUM(CASE WHEN m."movementType" = 'CUSTOMER_RETURN' THEN m."qtyIn" ELSE 0 END) AS "customerReturnsInQty",
    SUM(CASE WHEN m."movementType" = 'TRANSFER_IN' THEN m."qtyIn" ELSE 0 END) AS "transfersInQty",
    SUM(m."qtyIn") AS "totalInQty",
    SUM(CASE WHEN m."movementType" = 'SALE' AND LOWER(COALESCE(m."saleChannelName", '')) LIKE '%giao hàng%' THEN m."qtyOut" ELSE 0 END) AS "deliverySalesQty",
    SUM(CASE WHEN m."movementType" = 'SALE' AND LOWER(COALESCE(m."saleChannelName", '')) LIKE '%trực tiếp%' THEN m."qtyOut" ELSE 0 END) AS "directSalesQty",
    SUM(CASE WHEN m."movementType" = 'SALE' AND LOWER(COALESCE(m."saleChannelName", '')) LIKE '%kho%' THEN m."qtyOut" ELSE 0 END) AS "warehouseSalesQty",
    SUM(CASE WHEN m."movementType" = 'SALE' THEN m."qtyOut" ELSE 0 END) AS "netSalesQty",
    SUM(CASE WHEN m."movementType" = 'SUPPLIER_RETURN' THEN m."qtyOut" ELSE 0 END) AS "supplierReturnsOutQty",
    SUM(CASE WHEN m."movementType" = 'TRANSFER_OUT' THEN m."qtyOut" ELSE 0 END) AS "transfersOutQty",
    SUM(m."qtyOut") AS "totalOutQty"
FROM {{ ref('factInventoryMovements') }} AS m
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = m."dateKey"
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchSk" = m."branchSk"
WHERE m."reportingStatus" = 'included'
GROUP BY
    d."fullDate",
    d."yearMonth",
    d."dayOfMonth",
    m."branchId",
    COALESCE(b."branchName", 'Unknown Branch')
