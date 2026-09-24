{#
    Parse "10%", "0.10", "0,10" or an empty cell into a fraction between 0
    and 1. An empty discount really means no discount, so 0 is the default.
#}
{% macro parse_percent(column) -%}
    {%- set value = "btrim(" ~ column ~ ")" -%}
    case
        when {{ value }} ~ '^[0-9]+([.,][0-9]+)?%$'
            then replace(replace({{ value }}, '%', ''), ',', '.')::numeric / 100
        when {{ value }} ~ '^[0-9]*[.,][0-9]+$'
            then replace({{ value }}, ',', '.')::numeric
        -- A bare integer is percentage points: "15" is 15%, not 1500%
        when {{ value }} ~ '^[0-9]+$'
            then {{ value }}::numeric / 100
        else 0
    end
{%- endmacro %}
