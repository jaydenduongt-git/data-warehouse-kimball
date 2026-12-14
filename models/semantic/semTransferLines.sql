SELECT
    f."transferLineSk",
    f."transferId",
    f."transferCode",
    f."statusCode",
    f."transferredDate",
    f."transferredDateKey",
    d."fullDate" AS "transferredCalendarDate",
    d."yearMonth",
    f."receivedDate",
    fb."branchName" AS "fromBranchName",
    tb."branchName" AS "toBranchName",
    p."productCode",
    p."productName",
    p."categoryName",
    f."sendQuantity",
    f."receiveQuantity",
    f."transferredQuantity",
    f."totalTransferVnd",
    f."totalReceiveVnd",
    f."currencyCode"
FROM {{ ref('factTransferLines') }} AS f
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = f."transferredDateKey"
LEFT JOIN {{ ref('dimBranch') }} AS fb ON fb."branchSk" = f."fromBranchSk"
LEFT JOIN {{ ref('dimBranch') }} AS tb ON tb."branchSk" = f."toBranchSk"
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productSk" = f."productSk"
