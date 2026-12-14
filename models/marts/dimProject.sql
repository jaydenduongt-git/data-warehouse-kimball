-- DEC-006: Canonical dimProject mapping with explicit Unassigned fallback
WITH "branchProjects" AS (
    SELECT
        MD5('BRANCH-' || b."branchId"::TEXT) AS "projectSk",
        'BRANCH-' || b."branchId"::TEXT AS "projectCode",
        COALESCE(NULLIF(TRIM(b."branchName"), ''), 'Branch ' || b."branchId"::TEXT) AS "projectName",
        b."branchId" AS "branchId",
        FALSE AS "isUnassigned",
        CURRENT_TIMESTAMP AS "loadedDate"
    FROM {{ ref('stgBranches') }} AS b
),

"unassignedProject" AS (
    SELECT
        MD5('UNASSIGNED') AS "projectSk",
        'UNASSIGNED'::TEXT AS "projectCode",
        'Unassigned'::TEXT AS "projectName",
        NULL::INTEGER AS "branchId",
        TRUE AS "isUnassigned",
        CURRENT_TIMESTAMP AS "loadedDate"
)

SELECT * FROM "branchProjects"
UNION ALL
SELECT * FROM "unassignedProject"
