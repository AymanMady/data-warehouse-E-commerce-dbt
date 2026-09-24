-- The calendar must be wider than the data. Orders running past date_end would
-- be dropped by the inner join in fact_sales, without any error.

select
    min(order_date) as first_order_date,
    max(order_date) as last_order_date,
    cast('{{ var("date_start") }}' as date) as calendar_starts,
    cast('{{ var("date_end") }}' as date)   as calendar_ends

from {{ ref('int_order_items_enriched') }}

having min(order_date) < cast('{{ var("date_start") }}' as date)
    or max(order_date) > cast('{{ var("date_end") }}' as date)
