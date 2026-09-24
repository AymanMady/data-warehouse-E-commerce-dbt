-- The mart must agree with the star schema it was built from.
-- A singular test is a SELECT that must return no rows.

with warehouse_total as (

    select sum(revenue_amount) as revenue
    from {{ ref('fact_sales') }}

),

mart_total as (

    select sum(revenue) as revenue
    from {{ ref('mart_monthly_revenue') }}

)

select
    warehouse_total.revenue as warehouse_revenue,
    mart_total.revenue      as mart_revenue,
    warehouse_total.revenue - mart_total.revenue as difference

from warehouse_total
cross join mart_total
-- One cent of tolerance: these are rounded numerics
where abs(warehouse_total.revenue - mart_total.revenue) > 0.01
