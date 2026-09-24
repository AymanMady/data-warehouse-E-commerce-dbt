-- One clean row per product.
-- Products without a readable, positive price are dropped: they would become
-- free revenue downstream.

with source as (

    select * from {{ source('raw', 'products') }}

),

cleaned as (

    select
        {{ parse_integer('product_id') }}                          as product_id,
        {{ clean_text('product_name') }}                           as product_name,
        coalesce(initcap({{ clean_text('category') }}), 'Unknown') as category,
        {{ parse_amount('unit_price') }}                           as unit_price,
        -- The source writes yes as true, TRUE, 1, yes or Y
        lower(btrim(is_active)) in ('true', '1', 'yes', 'y')       as is_active,
        _loaded_at                                                 as loaded_at

    from source

),

deduplicated as (

    select
        *,
        row_number() over (partition by product_id order by unit_price desc) as row_priority

    from cleaned

)

select
    product_id,
    product_name,
    category,
    unit_price,
    is_active,
    loaded_at

from deduplicated
where row_priority = 1
  and product_id is not null
  and unit_price > 0
