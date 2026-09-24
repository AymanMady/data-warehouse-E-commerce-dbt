-- A cancelled or returned line earns nothing; every other line earns exactly
-- its net amount.

select
    sales_key,
    order_id,
    order_status,
    is_revenue_order,
    net_amount,
    revenue_amount

from {{ ref('fact_sales') }}

where (is_revenue_order     and revenue_amount <> net_amount)
   or (not is_revenue_order and revenue_amount <> 0)
