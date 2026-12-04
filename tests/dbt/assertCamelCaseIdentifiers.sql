-- Singular dbt test: fail if any table or column in target schemas folded to all-lowercase
-- (catches unquoted camelCase identifiers in PostgreSQL DDL / dbt models).
SELECT
    table_schema,
    table_name,
    column_name
FROM information_schema.columns
WHERE
    table_schema IN ('stg', 'quarantine', 'analytics', 'sem')
    AND (
        table_name = LOWER(table_name)
        OR column_name = LOWER(column_name)
    )
    -- Allow single-word lowercase identifiers (e.g., id, code, status, notes)
    AND (
        table_name ~ '[_]'
        OR column_name ~ '[_]'
        OR LENGTH(column_name) > 12 AND column_name = LOWER(column_name)
    )
