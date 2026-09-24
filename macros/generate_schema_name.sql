{#
    Write each model to its own schema (staging, intermediate, warehouse,
    mart) instead of dbt's default <target>_<custom> prefix. Delete this file
    to get the default back.
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
