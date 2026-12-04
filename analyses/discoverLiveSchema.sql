-- Read-only schema discovery query for verifying live source tables and columns
-- before implementing dbt staging models. Replace 'preProd' if inspecting 'dev' or 'prod'.
SELECT
    table_schema,
    table_name,
    ordinal_position,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema IN ('preProd', 'dev', 'public')
ORDER BY table_schema, table_name, ordinal_position;
