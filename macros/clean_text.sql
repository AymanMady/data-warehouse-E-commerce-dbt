{# Trim, collapse repeated spaces, and turn empty strings into NULL. #}
{% macro clean_text(column) -%}
    nullif(btrim(regexp_replace({{ column }}, '\s+', ' ', 'g')), '')
{%- endmacro %}
