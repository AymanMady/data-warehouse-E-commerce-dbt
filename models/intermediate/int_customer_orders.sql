-- One row per customer who has ordered: first and last order, counts, revenue.
-- Lives here because both dim_customer and mart_customer_rfm need it.
-- Cancelled and returned orders are not purchases, so they are excluded.

with order_lines as (

    select * from {{ ref('int_order_items_enriched') }}
    where is_revenue_order

),

per_customer as (

    select
        customer_id,
        min(order_date)                  as first_order_date,
        max(order_date)                  as last_order_date,
        count(distinct order_id)         as orders_count,
        count(*)                         as order_lines_count,
        sum(quantity)                    as units_bought,
        sum(net_amount)                  as lifetime_revenue,
        sum(discount_amount)             as lifetime_discount,
        count(distinct product_category) as categories_bought,
        count(distinct store_id)         as stores_visited

    from order_lines
    group by customer_id

)

select
    *,
    round(lifetime_revenue / orders_count, 2)      as average_order_value,
    (last_order_date - first_order_date)           as customer_tenure_days,
    -- Measured from the most recent order in the warehouse, not from today, so
    -- a fixed dataset does not age
    max(last_order_date) over () - last_order_date as days_since_last_order

from per_customer
