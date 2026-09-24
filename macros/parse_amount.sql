{#
    Parse "89.90", "89,90" or "89,90 EUR".
    Anything else becomes NULL, not 0: a missing price is not a free product.
#}
{% macro parse_amount(column) -%}
    {%- set value = "upper(btrim(" ~ column ~ "))" -%}
    case
        when {{ value }} ~ '^-?[0-9]+([.,][0-9]+)?( ?EUR)?$'
            then replace(replace(replace({{ value }}, 'EUR', ''), ' ', ''), ',', '.')::numeric
    end
{%- endmacro %}
