SELECT
    MD5(CONCAT(CAST(d."transferId" AS VARCHAR), '|', CAST(d."transferDetailId" AS VARCHAR))) AS "transferLineSk",
    d."transferId",
    d."transferDetailId",
    h."transferCode",
    h."statusCode",
    h."noteBySource",
    h."noteByDestination",
    h."transferredDate",
    h."transferredDateKey",
    h."receivedDate",
    COALESCE(fb."branchSk", MD5('-1')) AS "fromBranchSk",
    COALESCE(h."fromBranchId", -1) AS "fromBranchId",
    COALESCE(tb."branchSk", MD5('-1')) AS "toBranchSk",
    COALESCE(h."toBranchId", -1) AS "toBranchId",
    COALESCE(p."productSk", MD5('-1')) AS "productSk",
    COALESCE(d."productId", -1) AS "productId",
    COALESCE(u."userSk", MD5('-1')) AS "createdByUserSk",
    d."sendQuantity",
    d."receiveQuantity",
    d."transferredQuantity",
    d."sendPriceVnd",
    d."receivePriceVnd",
    d."totalTransferVnd",
    d."totalReceiveVnd",
    'VND' AS "currencyCode",
    d."updatedDate"
FROM {{ ref('stgTransferDetails') }} AS d
INNER JOIN {{ ref('stgTransfers') }} AS h
    ON h."transferId" = d."transferId"
LEFT JOIN {{ ref('dimBranch') }} AS fb
    ON fb."branchId" = h."fromBranchId"
LEFT JOIN {{ ref('dimBranch') }} AS tb
    ON tb."branchId" = h."toBranchId"
LEFT JOIN {{ ref('dimProduct') }} AS p
    ON p."productId" = d."productId"
LEFT JOIN {{ ref('dimUser') }} AS u
    ON u."userId" = h."createdByUserId"
