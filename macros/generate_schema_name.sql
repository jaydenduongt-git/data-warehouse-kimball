{% macro generate_schema_name(custom_schema_name, node) -%}
    {#
      Route models cleanly without target_schema prefix concatenation:
      - Marts configured with +schema: analytics land directly in `analytics`
      - Staging/intermediate/quarantine/semantic land in `stg`, `int`, `quarantine`, `sem`
      - Dev overrides can still set PMK_DW_SCHEMA if isolated per-developer schemas are needed
    #}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
