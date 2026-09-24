{#
    Cast text to an integer, returning NULL instead of raising.
    A plain ::int would abort the whole model over one bad cell.
#}
{% macro parse_integer(column) -%}
    {%- set value = "btrim(" ~ column ~ ")" -%}
    case when {{ value }} ~ '^-?[0-9]+$' then {{ value }}::bigint end
{%- endmacro %}
