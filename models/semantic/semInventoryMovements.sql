SELECT
    m."movementSk",
    m."movementType",
    m."saleChannelName",
    m."dateKey",
    d."fullDate" AS "movementCalendarDate",
    d."yearMonth",
    m."movementDate",
    b."branchName",
    p."productCode",
    p."productName",
    p."categoryName",
    m."docId",
    m."docCode",
    m."qtyIn",
    m."qtyOut",
    m."netQty",
    m."sendQuantity",
    m."receiveQuantity",
    m."transitVarianceQty",
    m."reportingStatus"
FROM {{ ref('factInventoryMovements') }} AS m
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = m."dateKey"
LEFT JOIN {{ ref('dimBranch') }} AS b ON b."branchSk" = m."branchSk"
LEFT JOIN {{ ref('dimProduct') }} AS p ON p."productSk" = m."productSk"
