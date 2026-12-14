WITH "firstOrders" AS (
    SELECT
        "customerCode",
        MIN("eventAt") AS "firstQualifyingOrderAt"
    FROM {{ ref('factCustomerOrders') }}
    WHERE "isQualifyingLifecycleOrder" = TRUE
    GROUP BY "customerCode"
)

SELECT
    MD5(CONCAT(
        COALESCE(l."leadSource", ''), '|',
        COALESCE(l."customerCode", ''), '|',
        COALESCE(l."maskedPhone", ''), '|',
        COALESCE(CAST(l."receivedAt" AS VARCHAR), ''), '|',
        CAST(l."leadSeq" AS VARCHAR)
    )) AS "leadSk",
    l."leadSeq",
    l."receivedAt",
    l."receivedDateKey",
    l."leadSource",
    l."leadName",
    l."customerCode",
    c."customerSk",
    (c."customerSk" IS NOT NULL) AS "isCustomerMatched",
    l."isConverted" AS "isRawConverted",
    fo."firstQualifyingOrderAt",
    (
        c."customerSk" IS NOT NULL
        AND l."receivedAt" IS NOT NULL
        AND fo."firstQualifyingOrderAt" IS NOT NULL
        AND fo."firstQualifyingOrderAt" >= l."receivedAt"
    ) AS "isVerifiedConverted",
    CASE
        WHEN c."customerSk" IS NOT NULL AND fo."firstQualifyingOrderAt" IS NOT NULL AND l."receivedAt" IS NOT NULL AND fo."firstQualifyingOrderAt" >= l."receivedAt"
        THEN CAST(FLOOR(EXTRACT(EPOCH FROM (fo."firstQualifyingOrderAt" - l."receivedAt")) / 86400.0) AS INTEGER)
        ELSE NULL
    END AS "daysToFirstOrder",
    (
        c."customerSk" IS NOT NULL
        AND fo."firstQualifyingOrderAt" IS NOT NULL
        AND l."receivedAt" IS NOT NULL
        AND fo."firstQualifyingOrderAt" >= l."receivedAt"
        AND fo."firstQualifyingOrderAt" <= l."receivedAt" + INTERVAL '30 days'
    ) AS "isConverted30d",
    (
        c."customerSk" IS NOT NULL
        AND fo."firstQualifyingOrderAt" IS NOT NULL
        AND l."receivedAt" IS NOT NULL
        AND fo."firstQualifyingOrderAt" >= l."receivedAt"
        AND fo."firstQualifyingOrderAt" <= l."receivedAt" + INTERVAL '60 days'
    ) AS "isConverted60d",
    (
        c."customerSk" IS NOT NULL
        AND fo."firstQualifyingOrderAt" IS NOT NULL
        AND l."receivedAt" IS NOT NULL
        AND fo."firstQualifyingOrderAt" >= l."receivedAt"
        AND fo."firstQualifyingOrderAt" <= l."receivedAt" + INTERVAL '90 days'
    ) AS "isConverted90d",
    l."maskedPhone",
    l."region",
    l."projectModelName",
    l."interestedItems",
    l."currentStatus",
    l."convertedBranchName",
    l."zaloRep",
    l."branchRep",
    l."branchTransferAt",
    l."order1At",
    l."order2At",
    l."order3At",
    l."order1ValueVnd",
    l."order2ValueVnd",
    l."order3ValueVnd",
    l."avgOrderValueVnd",
    l."avgRepurchaseDays",
    l."productRating",
    l."serviceRating",
    l."nextAction",
    l."nonConversionReason",
    l."nextFollowUpAt",
    l."afterSalesAt",
    l."lastLeadUpdateAt",
    l."snapshotMonth",
    l."monthEndSnapshotAt",
    'VND' AS "currencyCode",
    l."updatedAt"
FROM {{ ref('stgCustomerLeadsAll') }} AS l
LEFT JOIN {{ ref('dimCustomer') }} AS c
    ON c."customerCode" = l."customerCode"
LEFT JOIN "firstOrders" AS fo
    ON fo."customerCode" = l."customerCode"
