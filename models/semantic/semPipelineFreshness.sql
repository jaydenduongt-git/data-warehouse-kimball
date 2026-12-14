SELECT
    MD5(CAST(mr."runId" AS VARCHAR)) AS "pipelineRunSk",
    mr."runId",
    mr."pipelineName",
    mr."startDataPeriod",
    mr."endDataPeriod",
    mr."status",
    {{ toHcmTimestamptz('mr."startExtractTime"') }} AS "startExtractTime",
    {{ toHcmTimestamptz('mr."endExtractTime"') }} AS "endExtractTime",
    mr."durationExtractMinutes",
    mr."recordsIngested",
    {{ toHcmTimestamptz('mr."updatedDate"') }} AS "updatedDate"
FROM {{ source('pmkDwRaw', 'masterRun') }} AS mr
WHERE mr."runId" IS NOT NULL
