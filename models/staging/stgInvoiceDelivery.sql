SELECT
    i."id"::BIGINT AS "invoiceId",
    i."code"::TEXT AS "invoiceCode",
    {{ toDateKey('i."purchaseDate"') }} AS "dateKey",
    i."branchId"::INTEGER AS "branchId",
    NULLIF(TRIM(i."invoiceDelivery"->>'statusValue'), '')::TEXT AS "deliveryStatusValue",
    (i."invoiceDelivery"->>'status')::INTEGER AS "deliveryStatusCode",
    NULLIF(TRIM(i."invoiceDelivery"->>'serviceType'), '')::TEXT AS "deliveryServiceType",
    NULLIF(TRIM(i."invoiceDelivery"->'partnerDelivery'->>'code'), '')::TEXT AS "deliveryPartnerCode",
    NULLIF(TRIM(i."invoiceDelivery"->'partnerDelivery'->>'name'), '')::TEXT AS "deliveryPartnerName",
    COALESCE((i."invoiceDelivery"->>'usingPriceCod')::BOOLEAN, FALSE) AS "usingPriceCod",
    (i."invoiceDelivery"->>'weight')::NUMERIC(12, 2) AS "deliveryWeightGram",
    (i."invoiceDelivery"->>'length')::NUMERIC(12, 2) AS "deliveryLengthCm",
    (i."invoiceDelivery"->>'width')::NUMERIC(12, 2) AS "deliveryWidthCm",
    (i."invoiceDelivery"->>'height')::NUMERIC(12, 2) AS "deliveryHeightCm",
    {{ toHcmTimestamptz('i."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'invoices') }} AS i
WHERE i."id" IS NOT NULL
  AND i."invoiceDelivery" IS NOT NULL
