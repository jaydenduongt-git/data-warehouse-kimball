WITH "groupCounts" AS (
    SELECT
        "customerId",
        COUNT(*) AS "groupCount"
    FROM {{ ref('stgCustomerGroupDetails') }}
    GROUP BY "customerId"
)

SELECT
    d."groupDetailId",
    d."customerGroupId",
    g."customerGroupName",
    d."customerId",
    d."memberType",
    CAST(1.0 / NULLIF(gc."groupCount", 0) AS NUMERIC(10, 6)) AS "allocationWeight",
    d."updatedDate"
FROM {{ ref('stgCustomerGroupDetails') }} AS d
INNER JOIN {{ ref('stgCustomerGroups') }} AS g
    ON g."customerGroupId" = d."customerGroupId"
INNER JOIN "groupCounts" AS gc
    ON gc."customerId" = d."customerId"
