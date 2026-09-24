{#
    The revenue rule: a cancelled or returned order earns nothing.
    The status list lives in dbt_project.yml (var: non_revenue_statuses).
#}
{% macro is_revenue(status_column) -%}
    {{ status_column }} not in (
        {%- for status in var('non_revenue_statuses') -%}
            '{{ status }}'{{ ", " if not loop.last }}
        {%- endfor -%}
    )
{%- endmacro %}
