-- One row per store. Revenue alone flatters old stores and big cities, so
-- revenue per active month and average order value sit next to it.

with sales as (

    select
        dim_store.store_id,
        dim_store.store_name,
        dim_store.channel,
        dim_store.city,
        dim_store.country,
        dim_store.region,
        dim_store.opened_date,
        dim_date.year_month,
        fact_sales.*

    from {{ ref('fact_sales') }} as fact_sales
    inner join {{ ref('dim_store') }} as dim_store
        on fact_sales.store_sk = dim_store.store_sk
    inner join {{ ref('dim_date') }} as dim_date
        on fact_sales.date_key = dim_date.date_key

),

per_store as (

    select
        store_id,
        store_name,
        channel,
        city,
        country,
        region,
        opened_date,

        count(distinct order_id)    filter (where is_revenue_order)     as orders,
        count(distinct customer_sk) filter (where is_revenue_order)     as customers,
        count(distinct year_month)  filter (where is_revenue_order)     as active_months,
        cast(sum(revenue_quantity) as bigint)                           as units_sold,
        sum(revenue_amount)                                             as revenue,
        sum(discount_amount)        filter (where is_revenue_order)     as discount_given,
        count(distinct order_id)    filter (where not is_revenue_order) as cancelled_or_returned_orders

    from sales
    group by store_id, store_name, channel, city, country, region, opened_date

)

select
    *,
    round(revenue / nullif(orders, 0), 2)                              as average_order_value,
    round(revenue / nullif(active_months, 0), 2)                       as revenue_per_active_month,
    round(revenue / nullif(customers, 0), 2)                           as revenue_per_customer,
    round(100 * revenue / sum(revenue) over (), 2)                     as revenue_share_pct,
    round(100 * revenue / sum(revenue) over (partition by channel), 2) as revenue_share_in_channel_pct,
    round(
        100.0 * cancelled_or_returned_orders
        / nullif(orders + cancelled_or_returned_orders, 0),
    2)                                                                 as cancellation_rate_pct,
    row_number() over (order by revenue desc)                          as revenue_rank

from per_store
