-- One row per catalogue product.
-- catalogue_price is the listed price; the price actually charged on a line
-- can differ (promotions) and lives in fact_sales.

with products as (

    select * from {{ ref('stg_products') }}

)

select
    {{ dbt_utils.generate_surrogate_key(['product_id']) }} as product_sk,
    product_id,

    product_name,
    category,
    unit_price                                             as catalogue_price,
    is_active,

    case
        when unit_price <  50 then 'Budget'
        when unit_price < 150 then 'Standard'
        when unit_price < 350 then 'Premium'
        else                       'High-end'
    end                                                    as price_band

from products
