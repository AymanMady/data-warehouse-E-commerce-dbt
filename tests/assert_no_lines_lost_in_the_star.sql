-- Every line that passed the intermediate quarantine must reach fact_sales.
-- The relationships tests prove no fact row points at a missing dimension;
-- this proves the four joins in fact_sales dropped nothing.

select
    order_lines.order_id,
    order_lines.line_number,
    order_lines.net_amount

from {{ ref('int_order_items_enriched') }} as order_lines
left join {{ ref('fact_sales') }} as fact_sales
    on  order_lines.order_id    = fact_sales.order_id
    and order_lines.line_number = fact_sales.line_number

where fact_sales.sales_key is null
