WITH "baseUsers" AS (
    SELECT
        MD5(CAST("userId" AS VARCHAR)) AS "userSk",
        "userId",
        "userName",
        "displayName",
        "retailerId",
        "maskedPhone",
        "updatedAt",
        CURRENT_TIMESTAMP AS "loadedAt"
    FROM {{ ref('stgUsers') }}
),

"unknownUser" AS (
    SELECT
        MD5('-1') AS "userSk",
        CAST(-1 AS BIGINT) AS "userId",
        CAST('unknown' AS VARCHAR) AS "userName",
        CAST('Unknown User' AS VARCHAR) AS "displayName",
        CAST(NULL AS INTEGER) AS "retailerId",
        CAST(NULL AS VARCHAR) AS "maskedPhone",
        CURRENT_TIMESTAMP AS "updatedAt",
        CURRENT_TIMESTAMP AS "loadedAt"
    WHERE NOT EXISTS (
        SELECT 1 FROM "baseUsers" AS u WHERE u."userId" = -1
    )
)

SELECT * FROM "baseUsers"
UNION ALL
SELECT * FROM "unknownUser"
