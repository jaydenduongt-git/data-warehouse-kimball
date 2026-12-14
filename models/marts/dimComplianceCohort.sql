SELECT
    MD5("cohortKey") AS "cohortSk",
    "cohortKey",
    "cohortLabel",
    "startDate",
    "endDate",
    "updatedAt"
FROM {{ ref('stgComplianceCohortConfig') }}
