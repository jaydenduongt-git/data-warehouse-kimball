WITH "firstOrders" AS (
    SELECT
        "customerCode",
        MIN("eventDate") AS "firstQualifyingOrderDate"
    FROM {{ ref('factCustomerOrders') }}
    WHERE "isQualifyingLifecycleOrder" = TRUE
    GROUP BY "customerCode"
)

SELECT
    MD5(CONCAT(
        COALESCE(l."leadSource", ''), '|',
        COALESCE(l."customerCode", ''), '|',
        COALESCE(l."maskedPhone", ''), '|',
        COALESCE(CAST(l."receivedDate" AS VARCHAR), ''), '|',
        CAST(l."leadSeq" AS VARCHAR)
    )) AS "leadSk",
    l."leadSeq",
    l."receivedDate",
    l."receivedDateKey",
    l."leadSource",
    l."leadName",
    l."customerCode",
    c."customerSk",
    (c."customerSk" IS NOT NULL) AS "isCustomerMatched",
    l."isConverted" AS "isRawConverted",
    fo."firstQualifyingOrderDate",
    (
        c."customerSk" IS NOT NULL
        AND l."receivedDate" IS NOT NULL
        AND fo."firstQualifyingOrderDate" IS NOT NULL
        AND fo."firstQualifyingOrderDate" >= l."receivedDate"
    ) AS "isVerifiedConverted",
    CASE
        WHEN c."customerSk" IS NOT NULL AND fo."firstQualifyingOrderDate" IS NOT NULL AND l."receivedDate" IS NOT NULL AND fo."firstQualifyingOrderDate" >= l."receivedDate"
        THEN CAST(FLOOR(EXTRACT(EPOCH FROM (fo."firstQualifyingOrderDate" - l."receivedDate")) / 86400.0) AS INTEGER)
        ELSE NULL
    END AS "daysToFirstOrder",
    (
        c."customerSk" IS NOT NULL
        AND fo."firstQualifyingOrderDate" IS NOT NULL
        AND l."receivedDate" IS NOT NULL
        AND fo."firstQualifyingOrderDate" >= l."receivedDate"
        AND fo."firstQualifyingOrderDate" <= l."receivedDate" + INTERVAL '30 days'
    ) AS "isConverted30d",
    (
        c."customerSk" IS NOT NULL
        AND fo."firstQualifyingOrderDate" IS NOT NULL
        AND l."receivedDate" IS NOT NULL
        AND fo."firstQualifyingOrderDate" >= l."receivedDate"
        AND fo."firstQualifyingOrderDate" <= l."receivedDate" + INTERVAL '60 days'
    ) AS "isConverted60d",
    (
        c."customerSk" IS NOT NULL
        AND fo."firstQualifyingOrderDate" IS NOT NULL
        AND l."receivedDate" IS NOT NULL
        AND fo."firstQualifyingOrderDate" >= l."receivedDate"
        AND fo."firstQualifyingOrderDate" <= l."receivedDate" + INTERVAL '90 days'
    ) AS "isConverted90d",
    l."maskedPhone",
    l."region",
    l."projectModelName",
    l."interestedItems",
    l."currentStatus",
    l."convertedBranchName",
    l."zaloRep",
    l."branchRep",
    l."branchTransferDate",
    l."order1Date",
    l."order2Date",
    l."order3Date",
    l."order1ValueVnd",
    l."order2ValueVnd",
    l."order3ValueVnd",
    l."avgOrderValueVnd",
    l."avgRepurchaseDays",
    l."productRating",
    l."serviceRating",
    l."nextAction",
    l."nonConversionReason",
    l."nextFollowUpDate",
    l."afterSalesDate",
    l."lastLeadUpdateDate",
    l."snapshotMonth",
    l."monthEndSnapshotDate",
    'VND' AS "currencyCode",
    l."updatedDate"
FROM {{ ref('stgCustomerLeadsAll') }} AS l
LEFT JOIN {{ ref('dimCustomer') }} AS c
    ON c."customerCode" = l."customerCode"
LEFT JOIN "firstOrders" AS fo
    ON fo."customerCode" = l."customerCode"
