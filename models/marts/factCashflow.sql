SELECT
    MD5(CAST(cf."cashflowId" AS VARCHAR)) AS "cashflowSk",
    cf."cashflowId",
    cf."cashflowCode",
    cf."transDate",
    cf."transDateKey",
    COALESCE(b."branchSk", MD5('-1')) AS "branchSk",
    COALESCE(cf."branchId", -1) AS "branchId",
    COALESCE(u."userSk", MD5('-1')) AS "userSk",
    cf."partnerType",
    cf."partnerId",
    cf."partnerName",
    cf."cashFlowGroupId",
    cf."cashGroup",
    cf."origin",
    cf."paymentMethod",
    cf."amountVnd",
    cf."statusCode",
    cf."statusLabel",
    cf."usedForFinancialReporting",
    'VND' AS "currencyCode",
    cf."updatedDate"
FROM {{ ref('stgCashflow') }} AS cf
LEFT JOIN {{ ref('dimBranch') }} AS b
    ON b."branchId" = cf."branchId"
LEFT JOIN {{ ref('dimUser') }} AS u
    ON u."userId" = cf."userId"
