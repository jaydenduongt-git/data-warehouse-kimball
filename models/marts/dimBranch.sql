WITH "baseBranches" AS (
    SELECT
        MD5(CAST("branchId" AS VARCHAR)) AS "branchSk",
        "branchId",
        "branchName",
        CURRENT_TIMESTAMP AS "loadedDate"
    FROM {{ ref('stgBranches') }}
),

"unknownBranch" AS (
    SELECT
        MD5('-1') AS "branchSk",
        -1 AS "branchId",
        CAST('Unknown Branch' AS VARCHAR) AS "branchName",
        CURRENT_TIMESTAMP AS "loadedDate"
    WHERE NOT EXISTS (
        SELECT 1 FROM "baseBranches" AS b WHERE b."branchId" = -1
    )
)

SELECT * FROM "baseBranches"
UNION ALL
SELECT * FROM "unknownBranch"
