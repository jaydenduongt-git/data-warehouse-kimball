SELECT DISTINCT
    MD5(CONCAT(COALESCE(NULLIF(TRIM("locationName"), ''), 'UNKNOWN'), '|', COALESCE(NULLIF(TRIM("wardName"), ''), 'UNKNOWN'))) AS "geographySk",
    COALESCE(NULLIF(TRIM("locationName"), ''), 'UNKNOWN') AS "locationName",
    COALESCE(NULLIF(TRIM("wardName"), ''), 'UNKNOWN') AS "wardName"
FROM {{ ref('stgCustomers') }}
