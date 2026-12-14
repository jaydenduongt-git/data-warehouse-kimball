SELECT
    MD5("cohortKey") AS "cohortSk",
    "cohortKey",
    "cohortLabel",
    "startDate",
    "endDate",
    "updatedDate"
FROM {{ ref('stgComplianceCohortConfig') }}
