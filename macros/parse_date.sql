{# Parse the three date formats the sources use. Anything else becomes NULL. #}
{% macro parse_date(column) -%}
    {%- set value = "nullif(btrim(" ~ column ~ "), '')" -%}
    case
        when {{ value }} ~ '^\d{4}-\d{2}-\d{2}$' then to_date({{ value }}, 'YYYY-MM-DD')
        when {{ value }} ~ '^\d{2}/\d{2}/\d{4}$' then to_date({{ value }}, 'DD/MM/YYYY')
        when {{ value }} ~ '^\d{2}-\d{2}-\d{4}$' then to_date({{ value }}, 'DD-MM-YYYY')
    end
{%- endmacro %}
