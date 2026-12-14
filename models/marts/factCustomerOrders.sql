WITH "salesLineAgg" AS (
    SELECT
        "invoiceId",
        COUNT(*) AS "lineCount",
        SUM("quantity") AS "lineQuantity",
        SUM("netSalesAmount") AS "lineNetSalesVnd",
        SUM("cogsAmountVnd") AS "lineCogsVnd"
    FROM {{ ref('factSalesLines') }}
    GROUP BY "invoiceId"
),

"baseOrders" AS (
    SELECT
        MD5(CONCAT(i."sourceSystem", '|', CAST(i."invoiceId" AS VARCHAR))) AS "customerOrderSk",
        i."invoiceId",
        i."invoiceCode",
        i."sourceSystem",
        {{ toDateKey('i."eventDate"') }} AS "dateKey",
        i."eventDate",
        COALESCE(b."branchSk", MD5('-1')) AS "branchSk",
        COALESCE(i."branchId", -1) AS "branchId",
        COALESCE(dp."projectSk", MD5('UNASSIGNED')) AS "projectSk",
        COALESCE(dc."customerSk", CASE WHEN i."customerCode" = 'WALKIN' THEN MD5('WALKIN') ELSE MD5('-1') END) AS "customerSk",
        COALESCE(dc."customerVersionSk", CASE WHEN i."customerCode" = 'WALKIN' THEN MD5('WALKIN|0') ELSE MD5('-1|0') END) AS "customerVersionSk",
        i."customerCode",
        i."soldByUserId",
        i."saleChannelName",
        i."invoicePriceList",
        i."statusCode",
        i."statusValue",
        COALESCE(pr."reportingStatus", 'included') AS "reportingStatus",
        (sla."invoiceId" IS NOT NULL) AS "hasLineItems",
        (i."sourceSystem" = 'kiotvietImport') AS "isPreApiImport",
        COALESCE(sla."lineCount", 0) AS "lineCount",
        CAST(COALESCE(sla."lineQuantity", 0) AS NUMERIC(18, 4)) AS "orderQuantity",
        CAST(COALESCE(sla."lineNetSalesVnd", i."invoiceTotal") AS NUMERIC(18, 2)) AS "netSalesVnd",
        CAST(COALESCE(sla."lineCogsVnd", 0) AS NUMERIC(18, 2)) AS "cogsVnd",
        i."invoiceTotal",
        i."totalPayment",
        i."remainingOwedVnd",
        i."advanceOverpaidVnd",
        (
            i."statusCode" IN (1, 3)
            AND COALESCE(pr."reportingStatus", 'included') = 'included'
            AND dc."customerSk" IS NOT NULL
            AND COALESCE(i."customerCode", 'WALKIN') NOT IN ('WALKIN', 'UNKNOWN')
        ) AS "isQualifyingLifecycleOrder",
        i."updatedDate"
    FROM {{ ref('stgInvoices') }} AS i
    LEFT JOIN "salesLineAgg" AS sla
        ON sla."invoiceId" = i."invoiceId"
    LEFT JOIN {{ ref('dimBranch') }} AS b
        ON b."branchId" = i."branchId"
    LEFT JOIN {{ ref('dimProject') }} AS dp
        ON dp."branchId" = i."branchId"
    LEFT JOIN {{ ref('projectReportingRules') }} AS pr
        ON COALESCE(dp."projectCode", 'UNASSIGNED') = pr."projectKey"
    LEFT JOIN {{ ref('dimCustomer') }} AS dc
        ON dc."customerCode" = i."customerCode"
),

"sequenced" AS (
    SELECT
        bo.*,
        CASE
            WHEN bo."isQualifyingLifecycleOrder"
            THEN ROW_NUMBER() OVER (
                PARTITION BY bo."customerSk", bo."isQualifyingLifecycleOrder"
                ORDER BY bo."eventDate", bo."invoiceId"
            )
            ELSE NULL
        END AS "customerOrderSeq",
        CASE
            WHEN bo."isQualifyingLifecycleOrder"
            THEN LAG(bo."eventDate") OVER (
                PARTITION BY bo."customerSk", bo."isQualifyingLifecycleOrder"
                ORDER BY bo."eventDate", bo."invoiceId"
            )
            ELSE NULL
        END AS "prevOrderDate",
        MAX(CASE WHEN bo."isPreApiImport" THEN 1 ELSE 0 END) OVER (
            PARTITION BY bo."customerSk"
        ) AS "hasPreApiHistoryFlag"
    FROM "baseOrders" AS bo
)

SELECT
    "customerOrderSk",
    "invoiceId",
    "invoiceCode",
    "sourceSystem",
    "dateKey",
    "eventDate",
    "branchSk",
    "branchId",
    "projectSk",
    "customerSk",
    "customerVersionSk",
    "customerCode",
    "soldByUserId",
    "saleChannelName",
    "invoicePriceList",
    "statusCode",
    "statusValue",
    "reportingStatus",
    "hasLineItems",
    "isPreApiImport",
    ("hasPreApiHistoryFlag" = 1) AS "hasPreApiHistory",
    "lineCount",
    "orderQuantity",
    "netSalesVnd",
    "cogsVnd",
    "invoiceTotal",
    "totalPayment",
    "remainingOwedVnd",
    "advanceOverpaidVnd",
    "isQualifyingLifecycleOrder",
    "customerOrderSeq",
    "prevOrderDate",
    CASE
        WHEN "prevOrderDate" IS NOT NULL
        THEN CAST(FLOOR(EXTRACT(EPOCH FROM ("eventDate" - "prevOrderDate")) / 86400.0) AS INTEGER)
        ELSE NULL
    END AS "daysSincePrevOrder",
    ("customerOrderSeq" = 1) AS "isFirstOrder",
    (COALESCE("customerOrderSeq", 0) >= 2) AS "isRepeatOrder",
    "updatedDate"
FROM "sequenced"
