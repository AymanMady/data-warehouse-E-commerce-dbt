-- Revenue per month, with growth against last month and against the same month
-- last year. Built on fact_sales and dim_date, never on staging.

with sales as (

    select
        dim_date.year_month,
        dim_date.month_start_date,
        fact_sales.*

    from {{ ref('fact_sales') }} as fact_sales
    inner join {{ ref('dim_date') }} as dim_date
        on fact_sales.date_key = dim_date.date_key

),

monthly as (

    select
        year_month,
        month_start_date,

        count(distinct order_id)    filter (where is_revenue_order)     as orders,
        count(distinct customer_sk) filter (where is_revenue_order)     as customers,
        cast(sum(revenue_quantity) as bigint)                           as units_sold,
        sum(revenue_amount)                                             as revenue,
        sum(discount_amount)        filter (where is_revenue_order)     as discount_given,
        count(distinct order_id)    filter (where not is_revenue_order) as cancelled_or_returned_orders

    from sales
    group by year_month, month_start_date

)

select
    year_month,
    month_start_date,
    orders,
    customers,
    units_sold,
    revenue,
    discount_given,
    cancelled_or_returned_orders,

    -- Revenue / distinct orders: an order with four lines counts once
    round(revenue / nullif(orders, 0), 2)                 as average_order_value,
    round(revenue / nullif(customers, 0), 2)              as revenue_per_customer,

    lag(revenue) over (order by month_start_date)         as previous_month_revenue,
    round(
        100 * (revenue - lag(revenue) over (order by month_start_date))
        / nullif(lag(revenue) over (order by month_start_date), 0),
    1)                                                    as revenue_growth_pct,

    -- Twelve rows back is the same month last year
    lag(revenue, 12) over (order by month_start_date)     as same_month_last_year_revenue,
    round(
        100 * (revenue - lag(revenue, 12) over (order by month_start_date))
        / nullif(lag(revenue, 12) over (order by month_start_date), 0),
    1)                                                    as revenue_yoy_growth_pct,

    sum(revenue) over (
        order by month_start_date
        rows between unbounded preceding and current row
    )                                                     as revenue_running_total

from monthly
