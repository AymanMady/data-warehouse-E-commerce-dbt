-- One clean row per order header.
-- Orders with an unreadable date are dropped: every analysis downstream is a
-- time series, and a NULL month is worse than a missing row.

with source as (

    select * from {{ source('raw', 'orders') }}

),

cleaned as (

    select
        {{ parse_integer('order_id') }}           as order_id,
        {{ parse_integer('customer_id') }}        as customer_id,
        {{ parse_integer('store_id') }}           as store_id,
        {{ parse_date('order_date') }}            as order_date,
        lower({{ clean_text('status') }})         as order_status,
        lower({{ clean_text('payment_method') }}) as payment_method,
        _loaded_at                                as loaded_at

    from source

),

deduplicated as (

    select
        *,
        row_number() over (partition by order_id order by order_date desc nulls last) as row_priority

    from cleaned

)

select
    order_id,
    customer_id,
    store_id,
    order_date,
    order_status,
    payment_method,
    {{ is_revenue('order_status') }} as is_revenue_order,
    loaded_at

from deduplicated
where row_priority = 1
  and order_id is not null
  and order_date is not null
