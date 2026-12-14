SELECT
    MD5(CONCAT('PURCHASE|', po."purchaseOrderLineSk")) AS "movementSk",
    'PURCHASE' AS "movementType",
    'Direct' AS "saleChannelName",
    po."purchaseDateKey" AS "dateKey",
    po."purchaseDate" AS "movementDate",
    po."branchId",
    po."branchSk",
    po."productId",
    po."productSk",
    po."purchaseOrderId" AS "docId",
    po."purchaseOrderCode" AS "docCode",
    po."quantity" AS "qtyIn",
    CAST(0 AS NUMERIC(18, 4)) AS "qtyOut",
    po."quantity" AS "netQty",
    po."quantity" AS "sendQuantity",
    po."quantity" AS "receiveQuantity",
    CAST(0 AS NUMERIC(18, 4)) AS "transitVarianceQty",
    'included' AS "reportingStatus"
FROM {{ ref('factPurchaseOrderLines') }} AS po
WHERE po."statusId" = 3

UNION ALL

SELECT
    MD5(CONCAT('CUSTOMER_RETURN|', ret."returnLineSk")) AS "movementSk",
    'CUSTOMER_RETURN' AS "movementType",
    'Return' AS "saleChannelName",
    ret."dateKey",
    ret."eventDate" AS "movementDate",
    ret."branchId",
    COALESCE(b."branchSk", MD5('-1')) AS "branchSk",
    ret."productId",
    COALESCE(p."productSk", MD5('-1')) AS "productSk",
    ret."returnId" AS "docId",
    ret."returnCode" AS "docCode",
    ret."quantity" AS "qtyIn",
    CAST(0 AS NUMERIC(18, 4)) AS "qtyOut",
    ret."quantity" AS "netQty",
    ret."quantity" AS "sendQuantity",
    ret."quantity" AS "receiveQuantity",
    CAST(0 AS NUMERIC(18, 4)) AS "transitVarianceQty",
    ret."reportingStatus"
FROM {{ ref('factReturnLines') }} AS ret
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchId" = ret."branchId"
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productId" = ret."productId"
WHERE ret."statusCode" = 1

UNION ALL

SELECT
    MD5(CONCAT('TRANSFER_IN|', tr."transferLineSk")) AS "movementSk",
    'TRANSFER_IN' AS "movementType",
    'Transfer' AS "saleChannelName",
    {{ toDateKey('COALESCE(tr."receivedDate", tr."transferredDate")') }} AS "dateKey",
    COALESCE(tr."receivedDate", tr."transferredDate") AS "movementDate",
    tr."toBranchId" AS "branchId",
    tr."toBranchSk" AS "branchSk",
    tr."productId",
    tr."productSk",
    tr."transferId" AS "docId",
    tr."transferCode" AS "docCode",
    tr."receiveQuantity" AS "qtyIn",
    CAST(0 AS NUMERIC(18, 4)) AS "qtyOut",
    tr."receiveQuantity" AS "netQty",
    tr."sendQuantity",
    tr."receiveQuantity",
    CAST(0 AS NUMERIC(18, 4)) AS "transitVarianceQty",
    'included' AS "reportingStatus"
FROM {{ ref('factTransferLines') }} AS tr
WHERE tr."statusCode" = 3

UNION ALL

SELECT
    MD5(CONCAT('TRANSFER_OUT|', tr."transferLineSk")) AS "movementSk",
    'TRANSFER_OUT' AS "movementType",
    'Transfer' AS "saleChannelName",
    tr."transferredDateKey" AS "dateKey",
    tr."transferredDate" AS "movementDate",
    tr."fromBranchId" AS "branchId",
    tr."fromBranchSk" AS "branchSk",
    tr."productId",
    tr."productSk",
    tr."transferId" AS "docId",
    tr."transferCode" AS "docCode",
    CAST(0 AS NUMERIC(18, 4)) AS "qtyIn",
    tr."receiveQuantity" AS "qtyOut",
    -tr."receiveQuantity" AS "netQty",
    tr."sendQuantity",
    tr."receiveQuantity",
    CAST(0 AS NUMERIC(18, 4)) AS "transitVarianceQty",
    'included' AS "reportingStatus"
FROM {{ ref('factTransferLines') }} AS tr
WHERE tr."statusCode" = 3

UNION ALL

SELECT
    MD5(CONCAT('SALE|', s."salesLineSk")) AS "movementSk",
    'SALE' AS "movementType",
    COALESCE(s."saleChannelName", 'Direct') AS "saleChannelName",
    s."dateKey",
    s."eventDate" AS "movementDate",
    s."branchId",
    COALESCE(b."branchSk", MD5('-1')) AS "branchSk",
    s."productId",
    COALESCE(p."productSk", MD5('-1')) AS "productSk",
    s."invoiceId" AS "docId",
    s."invoiceCode" AS "docCode",
    CAST(0 AS NUMERIC(18, 4)) AS "qtyIn",
    s."quantity" AS "qtyOut",
    -s."quantity" AS "netQty",
    s."quantity" AS "sendQuantity",
    s."quantity" AS "receiveQuantity",
    CAST(0 AS NUMERIC(18, 4)) AS "transitVarianceQty",
    s."reportingStatus"
FROM {{ ref('factSalesLines') }} AS s
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchId" = s."branchId"
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productId" = s."productId"
WHERE s."statusCode" = 1

UNION ALL

SELECT
    MD5(CONCAT('SUPPLIER_RETURN|', sr."supplierReturnLineSk")) AS "movementSk",
    'SUPPLIER_RETURN' AS "movementType",
    'SupplierReturn' AS "saleChannelName",
    sr."returnDateKey" AS "dateKey",
    sr."returnDate" AS "movementDate",
    COALESCE(b."branchId", -1) AS "branchId",
    COALESCE(b."branchSk", MD5('-1')) AS "branchSk",
    COALESCE(p."productId", -1) AS "productId",
    sr."productSk",
    CAST(NULL AS BIGINT) AS "docId",
    sr."returnCode" AS "docCode",
    CAST(0 AS NUMERIC(18, 4)) AS "qtyIn",
    sr."quantity" AS "qtyOut",
    -sr."quantity" AS "netQty",
    sr."quantity" AS "sendQuantity",
    sr."quantity" AS "receiveQuantity",
    CAST(0 AS NUMERIC(18, 4)) AS "transitVarianceQty",
    'included' AS "reportingStatus"
FROM {{ ref('factSupplierReturnLines') }} AS sr
LEFT JOIN {{ ref('dimBranch') }} AS b
    ON LOWER(TRIM(b."branchName")) = LOWER(TRIM(sr."branchName"))
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productSk" = sr."productSk"
WHERE sr."statusLabel" = 'ĐÃ TRẢ HÀNG'
