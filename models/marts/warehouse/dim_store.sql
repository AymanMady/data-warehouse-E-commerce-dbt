-- One row per store. An online storefront is a store like any other here, so
-- "online versus retail" stays a simple group by.

with stores as (

    select * from {{ ref('stg_stores') }}

),

regions as (

    select * from {{ ref('country_regions') }}

)

select
    {{ dbt_utils.generate_surrogate_key(['stores.store_id']) }} as store_sk,
    stores.store_id,

    stores.store_name,
    stores.channel,
    stores.channel = 'online'           as is_online,
    stores.city,
    stores.country,
    coalesce(regions.region, 'Unknown') as region,
    stores.opened_date

from stores
left join regions on stores.country = regions.country
