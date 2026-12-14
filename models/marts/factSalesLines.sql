-- DEC-001 / DEC-K15: Proportional header discount allocation (residual-preserving); subTotal already net of line discount; surcharge kept separate
-- DEC-K14: statusCode IN (1, 3) recognized for revenue; statusCode = 1 recognized for quantity
-- DEC-003: VND-only baseline ('VND')
-- DEC-004: KiotViet snapshot cost baseline (productInventories.cost)
-- DEC-005: API authoritative; imports backfill missing history via stgInvoices
-- DEC-006: Canonical dimProject with explicit Unassigned fallback
-- DEC-007: Tagged with reportingStatus from projectReportingRules
WITH "invoiceGrossTotals" AS (
    SELECT
        d."invoiceId",
        SUM(d."grossAmount")::NUMERIC(18, 2) AS "invoiceGrossTotal"
    FROM {{ ref('stgInvoiceDetails') }} AS d
    GROUP BY d."invoiceId"
),

"lineBase" AS (
    SELECT
        d."detailId",
        d."invoiceId",
        i."invoiceCode",
        i."sourceSystem",
        i."branchId",
        i."soldByUserId",
        i."customerCode",
        i."saleChannelName",
        i."invoicePriceList",
        i."description",
        i."discountRatio" AS "headerDiscountRatio",
        i."statusCode",
        d."productId",
        d."productCode",
        d."quantity",
        d."unitPrice",
        d."grossBeforeLineDiscountVnd",
        d."grossAmount",
        d."lineDiscount",
        d."lineDiscountTotalVnd",
        d."discountRatio" AS "lineDiscountRatio",
        i."headerDiscount",
        COALESCE(s."totalSurcharge", 0)::NUMERIC(18, 2) AS "headerSurcharge",
        COALESCE(gt."invoiceGrossTotal", 0)::NUMERIC(18, 2) AS "invoiceGrossTotal",
        COALESCE(inv."unitCostVnd", 0)::NUMERIC(18, 2) AS "unitCostVnd",
        i."eventDate"
    FROM {{ ref('stgInvoiceDetails') }} AS d
    INNER JOIN {{ ref('stgInvoices') }} AS i
        ON d."invoiceId" = i."invoiceId"
    LEFT JOIN "invoiceGrossTotals" AS gt
        ON d."invoiceId" = gt."invoiceId"
    LEFT JOIN {{ ref('stgInvoiceOrderSurcharges') }} AS s
        ON d."invoiceId" = s."invoiceId"
    LEFT JOIN {{ ref('stgProductInventories') }} AS inv
        ON d."productId" = inv."productId"
       AND i."branchId" = inv."branchId"
),

"allocatedHeader" AS (
    SELECT
        lb.*,
        CASE
            WHEN lb."invoiceGrossTotal" > 0
            THEN (
                ROUND(
                    (SUM(lb."grossAmount") OVER (
                        PARTITION BY lb."invoiceId"
                        ORDER BY lb."productId", lb."detailId"
                        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                    ) / lb."invoiceGrossTotal") * lb."headerDiscount",
                    2
                )
                - COALESCE(
                    ROUND(
                        (SUM(lb."grossAmount") OVER (
                            PARTITION BY lb."invoiceId"
                            ORDER BY lb."productId", lb."detailId"
                            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
                        ) / lb."invoiceGrossTotal") * lb."headerDiscount",
                        2
                    ),
                    0
                )
            )
            ELSE 0
        END::NUMERIC(18, 2) AS "allocatedDiscountAmount",
        ROUND(
            CASE
                WHEN lb."invoiceGrossTotal" > 0
                THEN lb."headerSurcharge" * (lb."grossAmount" / lb."invoiceGrossTotal")
                ELSE 0
            END,
            2
        )::NUMERIC(18, 2) AS "allocatedSurchargeAmount"
    FROM "lineBase" AS lb
)

SELECT
    MD5(lb."invoiceId"::TEXT || '-' || lb."detailId"::TEXT) AS "salesLineSk",
    lb."invoiceId",
    lb."invoiceCode",
    lb."detailId",
    {{ toDateKey('lb."eventDate"') }} AS "dateKey",
    COALESCE(dc."customerSk", CASE WHEN lb."customerCode" = 'WALKIN' THEN MD5('WALKIN') ELSE MD5('-1') END) AS "customerSk",
    COALESCE(dc."customerVersionSk", CASE WHEN lb."customerCode" = 'WALKIN' THEN MD5('WALKIN|0') ELSE MD5('-1|0') END) AS "customerVersionSk",
    COALESCE(dp."projectSk", MD5('UNASSIGNED')) AS "projectSk",
    lb."productId",
    lb."productCode",
    lb."branchId",
    lb."soldByUserId",
    lb."saleChannelName",
    lb."invoicePriceList",
    lb."quantity",
    lb."unitPrice",
    lb."grossBeforeLineDiscountVnd",
    lb."grossAmount",
    lb."lineDiscountTotalVnd",
    lb."lineDiscountRatio",
    lb."headerDiscountRatio",
    lb."description",
    lb."allocatedDiscountAmount",
    lb."allocatedSurchargeAmount",
    (lb."grossAmount" - lb."allocatedDiscountAmount")::NUMERIC(18, 2) AS "netSalesAmount",
    CASE
        WHEN lb."quantity" <> 0
        THEN ROUND((lb."grossAmount" - lb."allocatedDiscountAmount") / lb."quantity", 2)
        ELSE 0
    END::NUMERIC(18, 2) AS "netUnitPriceVnd",
    lb."unitCostVnd",
    ROUND(lb."quantity" * lb."unitCostVnd", 2)::NUMERIC(18, 2) AS "cogsAmountVnd",
    'VND'::TEXT AS "currencyCode",
    lb."statusCode",
    (lb."statusCode" IN (1, 3)) AS "isRevenueRecognized",
    (lb."statusCode" = 1) AS "isQuantityRecognized",
    COALESCE(pr."reportingStatus", 'included')::TEXT AS "reportingStatus",
    lb."sourceSystem",
    lb."eventDate",
    CURRENT_TIMESTAMP AS "loadedDate"
FROM "allocatedHeader" AS lb
LEFT JOIN {{ ref('dimCustomer') }} AS dc
    ON lb."customerCode" = dc."customerCode"
LEFT JOIN {{ ref('dimProject') }} AS dp
    ON lb."branchId" = dp."branchId"
LEFT JOIN {{ ref('projectReportingRules') }} AS pr
    ON COALESCE(dp."projectCode", 'UNASSIGNED') = pr."projectKey"
