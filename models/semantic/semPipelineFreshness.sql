SELECT
    MD5(CAST(mr."runId" AS VARCHAR)) AS "pipelineRunSk",
    mr."runId",
    mr."pipelineName",
    mr."startDataPeriod",
    mr."endDataPeriod",
    mr."status",
    mr."startExtractTime",
    mr."endExtractTime",
    mr."durationExtractMinutes",
    mr."recordsIngested",
    mr."updatedDate"
FROM {{ source('pmkDwRaw', 'masterRun') }} AS mr
WHERE mr."runId" IS NOT NULL
