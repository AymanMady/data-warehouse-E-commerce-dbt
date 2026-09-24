-- Practice on the star schema.
--
--     make psql       then paste a query
--     or Adminer at http://localhost:8082
--
-- Write your own query before reading the one below each question.


-- 1. Total revenue. Why revenue_amount and not net_amount?

select sum(revenue_amount) as revenue
from warehouse.fact_sales;

-- net_amount would include cancelled and returned orders.


-- 2. Revenue per year and quarter.

select
    dim_date.year_number,
    dim_date.quarter_name,
    sum(fact_sales.revenue_amount) as revenue
from warehouse.fact_sales
join warehouse.dim_date on fact_sales.date_key = dim_date.date_key
group by dim_date.year_number, dim_date.quarter_name
order by dim_date.year_number, dim_date.quarter_name;


-- 3. The ten best-selling products, with their category.

select
    dim_product.product_name,
    dim_product.category,
    sum(fact_sales.revenue_quantity) as units,
    sum(fact_sales.revenue_amount)   as revenue
from warehouse.fact_sales
join warehouse.dim_product on fact_sales.product_sk = dim_product.product_sk
group by dim_product.product_name, dim_product.category
order by revenue desc
limit 10;


-- 4. Online versus retail. An order has several lines, so do not divide by
--    the number of lines.

select
    dim_store.channel,
    count(distinct fact_sales.order_id)              as orders,
    sum(fact_sales.revenue_amount)                   as revenue,
    round(sum(fact_sales.revenue_amount)
          / count(distinct fact_sales.order_id), 2)  as average_order_value
from warehouse.fact_sales
join warehouse.dim_store on fact_sales.store_sk = dim_store.store_sk
where fact_sales.is_revenue_order
group by dim_store.channel;


-- 5. Weekend versus weekday, per channel.

select
    dim_store.channel,
    dim_date.is_weekend,
    count(distinct fact_sales.order_id) as orders,
    sum(fact_sales.revenue_amount)      as revenue
from warehouse.fact_sales
join warehouse.dim_date  on fact_sales.date_key = dim_date.date_key
join warehouse.dim_store on fact_sales.store_sk = dim_store.store_sk
where fact_sales.is_revenue_order
group by dim_store.channel, dim_date.is_weekend
order by dim_store.channel, dim_date.is_weekend;


-- 6. Month-over-month growth by hand (mart_monthly_revenue already has it).

with monthly as (
    select
        dim_date.year_month,
        sum(fact_sales.revenue_amount) as revenue
    from warehouse.fact_sales
    join warehouse.dim_date on fact_sales.date_key = dim_date.date_key
    group by dim_date.year_month
)
select
    year_month,
    revenue,
    lag(revenue) over (order by year_month) as previous_month,
    round(100 * (revenue - lag(revenue) over (order by year_month))
          / nullif(lag(revenue) over (order by year_month), 0), 1) as growth_pct
from monthly
order by year_month;


-- 7. Days with no sales. This is what a date dimension buys you: a group by
--    can only show days that exist in the data.

select dim_date.date_day, dim_date.day_name
from warehouse.dim_date
left join warehouse.fact_sales on fact_sales.date_key = dim_date.date_key
where dim_date.date_day between (select min(date_day)
                                 from warehouse.dim_date
                                 join warehouse.fact_sales using (date_key))
                            and (select max(date_day)
                                 from warehouse.dim_date
                                 join warehouse.fact_sales using (date_key))
  and fact_sales.sales_key is null
order by dim_date.date_day;


-- 8. Top three products per category.

with product_revenue as (
    select
        dim_product.category,
        dim_product.product_name,
        sum(fact_sales.revenue_amount) as revenue,
        row_number() over (partition by dim_product.category
                           order by sum(fact_sales.revenue_amount) desc) as rank_in_category
    from warehouse.fact_sales
    join warehouse.dim_product on fact_sales.product_sk = dim_product.product_sk
    group by dim_product.category, dim_product.product_name
)
select category, rank_in_category, product_name, revenue
from product_revenue
where rank_in_category <= 3
order by category, rank_in_category;


-- 9. How much revenue comes from the top 10% of customers?

with ranked as (
    select
        customer_id,
        lifetime_revenue,
        ntile(10) over (order by lifetime_revenue desc) as decile
    from warehouse.dim_customer
    where has_ordered
)
select
    decile,
    count(*)              as customers,
    sum(lifetime_revenue) as revenue,
    round(100 * sum(lifetime_revenue) / sum(sum(lifetime_revenue)) over (), 1) as share_pct
from ranked
group by decile
order by decile;


-- 10. Customers who signed up but never ordered. Only answerable because
--     dim_customer keeps non-buyers.

select country, count(*) as never_ordered
from warehouse.dim_customer
where not has_ordered
group by country
order by never_ordered desc;


-- 11. These two numbers must match (so does the test
--     assert_mart_revenue_matches_warehouse, on every build).

select
    (select sum(revenue_amount) from warehouse.fact_sales)      as warehouse_revenue,
    (select sum(revenue)        from mart.mart_monthly_revenue) as mart_revenue;


-- 12. Where did the rows go? The gaps are the cleaning rules doing their job.

select 'raw.order_items'      as layer, count(*) from raw.order_items
union all
select 'staging.stg_order_items', count(*) from staging.stg_order_items
union all
select 'int_order_items_enriched', count(*) from intermediate.int_order_items_enriched
union all
select 'warehouse.fact_sales', count(*) from warehouse.fact_sales;
