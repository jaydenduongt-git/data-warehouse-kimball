{% macro maskTail(expr) -%}
CASE
    WHEN NULLIF(TRIM({{ expr }}), '') IS NULL THEN NULL
    WHEN LENGTH(TRIM({{ expr }})) <= 4 THEN REPEAT('*', LENGTH(TRIM({{ expr }})))
    ELSE '***' || RIGHT(TRIM({{ expr }}), 4)
END
{%- endmacro %}
