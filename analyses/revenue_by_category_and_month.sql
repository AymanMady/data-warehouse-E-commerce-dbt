-- An analysis: SQL that dbt compiles but never runs. The right home for a
-- query you may want again, without adding a table to the warehouse.
--
--     dbt compile --select analysis:revenue_by_category_and_month
--
-- Which categories carry the November-December peak?

select
    dim_date.year_month,
    dim_product.category,
    sum(fact_sales.revenue_amount) as revenue,
    round(
        100 * sum(fact_sales.revenue_amount)
        / sum(sum(fact_sales.revenue_amount)) over (partition by dim_date.year_month),
    1)                             as share_of_month_pct,
    bool_or(dim_date.is_holiday_season) as is_holiday_season

from {{ ref('fact_sales') }} as fact_sales
inner join {{ ref('dim_date') }}    as dim_date    on fact_sales.date_key   = dim_date.date_key
inner join {{ ref('dim_product') }} as dim_product on fact_sales.product_sk = dim_product.product_sk

group by dim_date.year_month, dim_product.category
order by dim_date.year_month, revenue desc
