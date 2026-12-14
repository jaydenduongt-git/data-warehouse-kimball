-- DEC-002: Strict invoiceId match + explicit isUnlinkedInvoice flag
-- DEC-003: VND-only baseline ('VND')
-- DEC-006: Canonical dimProject with explicit Unassigned fallback
-- DEC-007: Tagged with reportingStatus from projectReportingRules
SELECT
    MD5(r."returnId"::TEXT || '-' || rd."returnDetailId"::TEXT) AS "returnLineSk",
    r."returnId",
    r."returnCode",
    rd."returnDetailId",
    r."invoiceId",
    (r."invoiceId" IS NULL OR inv."invoiceId" IS NULL) AS "isUnlinkedInvoice",
    {{ toDateKey('r."eventDate"') }} AS "dateKey",
    COALESCE(dc."customerSk", CASE WHEN r."customerCode" = 'WALKIN' THEN MD5('WALKIN') ELSE MD5('-1') END) AS "customerSk",
    COALESCE(dp."projectSk", MD5('UNASSIGNED')) AS "projectSk",
    rd."productId",
    rd."productCode",
    r."branchId",
    r."receivedByUserId",
    inv."soldByUserId",
    COALESCE(inv."saleChannelName", 'Return') AS "saleChannelName",
    inv."invoicePriceList",
    rd."quantity",
    rd."unitPrice",
    rd."returnSubTotal",
    rd."allocatedReturnDiscount",
    (rd."returnSubTotal" - rd."allocatedReturnDiscount")::NUMERIC(18, 2) AS "netReturnAmount",
    'VND'::TEXT AS "currencyCode",
    COALESCE(pinv."unitCostVnd", 0)::NUMERIC(18, 2) AS "unitCostVnd",
    ROUND(rd."quantity" * COALESCE(pinv."unitCostVnd", 0), 2)::NUMERIC(18, 2) AS "cogsReversalVnd",
    r."statusCode",
    (r."statusCode" = 1) AS "isRevenueRecognized",
    (r."statusCode" = 1) AS "isQuantityRecognized",
    COALESCE(pr."reportingStatus", 'included')::TEXT AS "reportingStatus",
    r."eventDate",
    CURRENT_TIMESTAMP AS "loadedDate"
FROM {{ ref('stgReturnDetails') }} AS rd
INNER JOIN {{ ref('stgReturns') }} AS r
    ON rd."returnId" = r."returnId"
LEFT JOIN {{ ref('stgInvoices') }} AS inv
    ON inv."invoiceId" = r."invoiceId"
LEFT JOIN {{ ref('dimCustomer') }} AS dc
    ON r."customerCode" = dc."customerCode"
LEFT JOIN {{ ref('dimProject') }} AS dp
    ON r."branchId" = dp."branchId"
LEFT JOIN {{ ref('projectReportingRules') }} AS pr
    ON COALESCE(dp."projectCode", 'UNASSIGNED') = pr."projectKey"
LEFT JOIN {{ ref('stgProductInventories') }} AS pinv
    ON rd."productId" = pinv."productId"
   AND r."branchId" = pinv."branchId"
