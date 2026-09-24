-- The centre of the star: one row per order line.
--
-- Grain: one row per (order_id, line_number). Every measure below can be summed
-- without double counting.
--
-- The joins to the dimensions are INNER: they swap source ids for surrogate
-- keys, and make a fact row pointing at an unknown dimension impossible.
--
-- Cancelled and returned lines are kept - the fact records what happened, and
-- revenue_amount applies the business rule.

with order_lines as (

    select * from {{ ref('int_order_items_enriched') }}

),

dim_customer as (

    select customer_sk, customer_id from {{ ref('dim_customer') }}

),

dim_product as (

    select product_sk, product_id from {{ ref('dim_product') }}

),

dim_store as (

    select store_sk, store_id from {{ ref('dim_store') }}

),

dim_date as (

    select date_key, date_day from {{ ref('dim_date') }}

)

select
    {{ dbt_utils.generate_surrogate_key(['order_lines.order_id', 'order_lines.line_number']) }} as sales_key,

    -- Foreign keys to the dimensions
    dim_date.date_key,
    dim_customer.customer_sk,
    dim_product.product_sk,
    dim_store.store_sk,

    -- Degenerate dimensions: no table of their own, but needed to group lines
    -- back into orders
    order_lines.order_id,
    order_lines.line_number,
    order_lines.order_status,
    order_lines.payment_method,
    order_lines.is_revenue_order,
    order_lines.price_from_catalogue,

    -- Measures
    order_lines.quantity,
    order_lines.unit_price,
    order_lines.discount_rate,
    order_lines.gross_amount,
    order_lines.discount_amount,
    order_lines.net_amount,
    case
        when order_lines.is_revenue_order then order_lines.net_amount
        else 0
    end                                       as revenue_amount,
    case
        when order_lines.is_revenue_order then order_lines.quantity
        else 0
    end                                       as revenue_quantity,

    cast('{{ run_started_at }}' as timestamp) as dbt_loaded_at

from order_lines
inner join dim_customer on order_lines.customer_id = dim_customer.customer_id
inner join dim_product  on order_lines.product_id  = dim_product.product_id
inner join dim_store    on order_lines.store_id    = dim_store.store_id
inner join dim_date     on order_lines.order_date  = dim_date.date_day
