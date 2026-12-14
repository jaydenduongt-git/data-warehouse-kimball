SELECT
    td."id"::BIGINT AS "transferDetailId",
    td."transferId"::BIGINT AS "transferId",
    td."productId"::BIGINT AS "productId",
    td."productCode"::TEXT AS "productCode",
    COALESCE(td."sendQuantity", 0)::NUMERIC(18, 4) AS "sendQuantity",
    COALESCE(td."receiveQuantity", 0)::NUMERIC(18, 4) AS "receiveQuantity",
    COALESCE(td."transferredQuantity", 0)::NUMERIC(18, 4) AS "transferredQuantity",
    COALESCE(td."sendPrice", td."price", 0)::NUMERIC(18, 2) AS "sendPriceVnd",
    COALESCE(td."receivePrice", td."price", 0)::NUMERIC(18, 2) AS "receivePriceVnd",
    COALESCE(td."totalTransfer", 0)::NUMERIC(18, 2) AS "totalTransferVnd",
    COALESCE(td."totalReceive", 0)::NUMERIC(18, 2) AS "totalReceiveVnd",
    {{ toHcmTimestamptz('td."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'transferDetails') }} AS td
WHERE td."id" IS NOT NULL
  AND td."transferId" IS NOT NULL
