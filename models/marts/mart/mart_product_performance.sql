-- One row per product sold, ranked, with an ABC class.
-- ABC is Pareto for stock: sort by revenue, accumulate, cut at 80% and 95%.

with sales as (

    select
        dim_product.product_id,
        dim_product.product_name,
        dim_product.category,
        dim_product.price_band,
        dim_product.catalogue_price,
        fact_sales.*

    from {{ ref('fact_sales') }} as fact_sales
    inner join {{ ref('dim_product') }} as dim_product
        on fact_sales.product_sk = dim_product.product_sk
    where fact_sales.is_revenue_order

),

per_product as (

    select
        product_id,
        product_name,
        category,
        price_band,
        catalogue_price,

        count(distinct order_id)      as orders,
        count(distinct customer_sk)   as customers,
        -- sum() of a bigint returns numeric in PostgreSQL; units are whole
        cast(sum(quantity) as bigint) as units_sold,
        sum(gross_amount)             as gross_revenue,
        sum(discount_amount)          as discount_given,
        sum(net_amount)               as revenue,
        round(avg(unit_price), 2)     as average_price_charged

    from sales
    group by product_id, product_name, category, price_band, catalogue_price

),

ranked as (

    select
        *,
        round(100 * revenue / sum(revenue) over (), 2)                   as revenue_share_pct,
        row_number() over (order by revenue desc)                        as revenue_rank,
        row_number() over (partition by category order by revenue desc)  as rank_in_category,
        round(
            100 * sum(revenue) over (order by revenue desc
                                     rows between unbounded preceding and current row)
            / sum(revenue) over (),
        2)                                                               as cumulative_revenue_pct

    from per_product

)

select
    *,
    case
        when cumulative_revenue_pct <= 80 then 'A'
        when cumulative_revenue_pct <= 95 then 'B'
        else                                   'C'
    end                                                                        as abc_class,
    -- How far below the catalogue price the product actually sells
    round(100 * (catalogue_price - average_price_charged) / catalogue_price, 1) as average_markdown_pct

from ranked
