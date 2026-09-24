-- One clean row per order line: the grain of fact_sales.
-- Impossible quantities are dropped. A missing price stays NULL and is
-- recovered from the catalogue in int_order_items_enriched.

with source as (

    select * from {{ source('raw', 'order_items') }}

),

cleaned as (

    select
        {{ parse_integer('order_id') }}     as order_id,
        {{ parse_integer('line_number') }}  as line_number,
        {{ parse_integer('product_id') }}   as product_id,
        {{ parse_integer('quantity') }}     as quantity,
        {{ parse_amount('unit_price') }}    as unit_price,
        {{ parse_percent('discount_pct') }} as discount_rate,
        _loaded_at                          as loaded_at

    from source

),

deduplicated as (

    select
        *,
        row_number() over (
            partition by order_id, line_number
            order by unit_price desc nulls last
        ) as row_priority

    from cleaned

)

select
    order_id,
    line_number,
    product_id,
    quantity,
    unit_price,
    discount_rate,
    loaded_at

from deduplicated
where row_priority = 1
  and order_id is not null
  and line_number is not null
  and product_id is not null
  and quantity > 0
