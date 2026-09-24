-- One row per order line, joined to its order and product, with the amounts
-- computed.
--
-- The joins are INNER on purpose: a line pointing at an order, product,
-- customer or store that does not exist stops here and never reaches the
-- warehouse.

with order_items as (

    select * from {{ ref('stg_order_items') }}

),

orders as (

    select * from {{ ref('stg_orders') }}

),

products as (

    select * from {{ ref('stg_products') }}

),

-- Joined for their existence, not for their columns
customers as (

    select customer_id from {{ ref('stg_customers') }}

),

stores as (

    select store_id from {{ ref('stg_stores') }}

),

joined as (

    select
        order_items.order_id,
        order_items.line_number,

        orders.customer_id,
        orders.store_id,
        orders.order_date,
        orders.order_status,
        orders.payment_method,
        orders.is_revenue_order,

        order_items.product_id,
        products.category                                     as product_category,
        order_items.quantity,
        -- When the export lost the price, fall back on the catalogue and flag it
        coalesce(order_items.unit_price, products.unit_price) as unit_price,
        order_items.unit_price is null                        as price_from_catalogue,
        order_items.discount_rate

    from order_items
    inner join orders    on order_items.order_id   = orders.order_id
    inner join products  on order_items.product_id = products.product_id
    inner join customers on orders.customer_id     = customers.customer_id
    inner join stores    on orders.store_id        = stores.store_id

),

amounts as (

    select
        *,
        round(quantity * unit_price, 2)                 as gross_amount,
        round(quantity * unit_price * discount_rate, 2) as discount_amount

    from joined

)

select
    order_id,
    line_number,
    customer_id,
    store_id,
    product_id,
    order_date,
    order_status,
    payment_method,
    is_revenue_order,
    product_category,
    quantity,
    unit_price,
    price_from_catalogue,
    discount_rate,
    gross_amount,
    discount_amount,
    -- Subtracted rather than recomputed, so the three amounts agree to the cent
    gross_amount - discount_amount as net_amount

from amounts
