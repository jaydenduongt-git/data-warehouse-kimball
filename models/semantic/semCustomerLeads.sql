SELECT
    f."leadSk",
    f."leadSeq",
    f."receivedAt",
    f."receivedDateKey",
    d."fullDate" AS "receivedDate",
    d."yearMonth",
    f."leadSource",
    f."leadName",
    f."customerCode",
    f."isConverted",
    f."maskedPhone",
    f."region",
    f."projectModelName",
    f."interestedItems",
    f."currentStatus",
    f."convertedBranchName",
    f."order1ValueVnd",
    f."order2ValueVnd",
    f."order3ValueVnd",
    f."avgOrderValueVnd",
    f."currencyCode"
FROM {{ ref('factCustomerLeads') }} AS f
LEFT JOIN {{ ref('dimDate') }} AS d ON d."dateKey" = f."receivedDateKey"
