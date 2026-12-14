-- DEC-001: Proportional header discount & surcharge allocation by gross line amount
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
        i."statusCode",
        d."productId",
        d."productCode",
        d."quantity",
        d."unitPrice",
        d."grossAmount",
        d."lineDiscount",
        i."headerDiscount",
        COALESCE(s."totalSurcharge", 0)::NUMERIC(18, 2) AS "headerSurcharge",
        COALESCE(gt."invoiceGrossTotal", 0)::NUMERIC(18, 2) AS "invoiceGrossTotal",
        COALESCE(inv."unitCostVnd", 0)::NUMERIC(18, 2) AS "unitCostVnd",
        i."eventAt"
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
)

SELECT
    MD5(lb."invoiceId"::TEXT || '-' || lb."detailId"::TEXT) AS "salesLineSk",
    lb."invoiceId",
    lb."invoiceCode",
    lb."detailId",
    {{ toDateKey('lb."eventAt"') }} AS "dateKey",
    COALESCE(dc."customerSk", MD5('WALKIN')) AS "customerSk",
    COALESCE(dp."projectSk", MD5('UNASSIGNED')) AS "projectSk",
    lb."productId",
    lb."productCode",
    lb."branchId",
    lb."soldByUserId",
    lb."saleChannelName",
    lb."invoicePriceList",
    lb."quantity",
    lb."unitPrice",
    lb."grossAmount",
    ROUND(
        lb."lineDiscount" + CASE
            WHEN lb."invoiceGrossTotal" > 0
            THEN lb."headerDiscount" * (lb."grossAmount" / lb."invoiceGrossTotal")
            ELSE 0
        END,
        2
    )::NUMERIC(18, 2) AS "allocatedDiscountAmount",
    ROUND(
        CASE
            WHEN lb."invoiceGrossTotal" > 0
            THEN lb."headerSurcharge" * (lb."grossAmount" / lb."invoiceGrossTotal")
            ELSE 0
        END,
        2
    )::NUMERIC(18, 2) AS "allocatedSurchargeAmount",
    ROUND(
        lb."grossAmount"
        - (lb."lineDiscount" + CASE
            WHEN lb."invoiceGrossTotal" > 0
            THEN lb."headerDiscount" * (lb."grossAmount" / lb."invoiceGrossTotal")
            ELSE 0
        END)
        + CASE
            WHEN lb."invoiceGrossTotal" > 0
            THEN lb."headerSurcharge" * (lb."grossAmount" / lb."invoiceGrossTotal")
            ELSE 0
        END,
        2
    )::NUMERIC(18, 2) AS "netSalesAmount",
    lb."unitCostVnd",
    ROUND(lb."quantity" * lb."unitCostVnd", 2)::NUMERIC(18, 2) AS "cogsAmountVnd",
    'VND'::TEXT AS "currencyCode",
    lb."statusCode",
    COALESCE(pr."reportingStatus", 'included')::TEXT AS "reportingStatus",
    lb."sourceSystem",
    lb."eventAt",
    CURRENT_TIMESTAMP AS "loadedAt"
FROM "lineBase" AS lb
LEFT JOIN {{ ref('dimCustomer') }} AS dc
    ON lb."customerCode" = dc."customerCode"
LEFT JOIN {{ ref('dimProject') }} AS dp
    ON lb."branchId" = dp."branchId"
LEFT JOIN {{ ref('projectReportingRules') }} AS pr
    ON COALESCE(dp."projectCode", 'UNASSIGNED') = pr."projectKey"
