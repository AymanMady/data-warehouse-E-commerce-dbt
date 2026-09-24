-- One clean row per customer.
-- Rows without an email are dropped: email is the business key.
-- When the same customer_id appears twice, the most recent row wins.

with source as (

    select * from {{ source('raw', 'customers') }}

),

cleaned as (

    select
        {{ parse_integer('customer_id') }}                         as customer_id,
        initcap({{ clean_text('first_name') }})                    as first_name,
        initcap({{ clean_text('last_name') }})                     as last_name,
        -- Lowercased before deduplicating: ALICE@... and alice@... are one person
        lower({{ clean_text('email') }})                           as email,
        initcap({{ clean_text('city') }})                          as city,
        coalesce(initcap({{ clean_text('country') }}), 'Unknown')  as country,
        {{ parse_date('signup_date') }}                            as signup_date,
        _loaded_at                                                 as loaded_at

    from source
    where {{ clean_text('email') }} is not null

),

deduplicated as (

    select
        *,
        row_number() over (
            partition by customer_id
            order by signup_date desc nulls last
        ) as row_priority

    from cleaned

)

select
    customer_id,
    first_name,
    last_name,
    first_name || ' ' || last_name as full_name,
    email,
    city,
    country,
    signup_date,
    loaded_at

from deduplicated
where row_priority = 1
  and customer_id is not null
