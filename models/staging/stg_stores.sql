-- One clean row per store, and the only place the online/retail wording is
-- normalised.

with source as (

    select * from {{ source('raw', 'stores') }}

),

cleaned as (

    select
        {{ parse_integer('store_id') }}                            as store_id,
        {{ clean_text('store_name') }}                             as store_name,
        lower({{ clean_text('channel') }})                         as channel,
        initcap({{ clean_text('city') }})                          as city,
        coalesce(initcap({{ clean_text('country') }}), 'Unknown')  as country,
        {{ parse_date('opened_date') }}                            as opened_date,
        _loaded_at                                                 as loaded_at

    from source

)

select * from cleaned
where store_id is not null
