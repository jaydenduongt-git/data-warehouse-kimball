{% macro toHcmTimestamptz(expr) -%}
    {# Interpret naive source timestamps as Asia/Ho_Chi_Minh and normalize to TIMESTAMPTZ #}
    ({{ expr }} AT TIME ZONE 'Asia/Ho_Chi_Minh')
{%- endmacro %}

{% macro toDateKey(timestamptzExpr) -%}
    {# Derive YYYYMMDD integer dateKey in Asia/Ho_Chi_Minh #}
    (TO_CHAR(({{ timestamptzExpr }} AT TIME ZONE 'Asia/Ho_Chi_Minh'), 'YYYYMMDD'))::INTEGER
{%- endmacro %}
