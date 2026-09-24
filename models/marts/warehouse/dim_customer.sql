-- One row per customer, including those who have never ordered - otherwise
-- "how many signups never came back?" has no answer.
--
-- Type 1 dimension: a change overwrites the old value, no history is kept.
-- Lifetime revenue is carried here so segmentation is a filter, not a join.

with customers as (

    select * from {{ ref('stg_customers') }}

),

regions as (

    select * from {{ ref('country_regions') }}

),

history as (

    select * from {{ ref('int_customer_orders') }}

)

select
    {{ dbt_utils.generate_surrogate_key(['customers.customer_id']) }} as customer_sk,
    customers.customer_id,

    customers.full_name,
    customers.first_name,
    customers.last_name,
    customers.email,
    customers.city,
    customers.country,
    coalesce(regions.region, 'Unknown')       as region,
    customers.signup_date,

    history.first_order_date,
    history.last_order_date,
    coalesce(history.orders_count, 0)         as orders_count,
    coalesce(history.units_bought, 0)         as units_bought,
    coalesce(history.lifetime_revenue, 0)     as lifetime_revenue,
    history.average_order_value,
    history.days_since_last_order,
    history.first_order_date is not null      as has_ordered,

    case
        when history.customer_id is null      then 'Prospect'
        when history.orders_count >= 10
         and history.lifetime_revenue >= 3000 then 'VIP'
        when history.orders_count >= 5        then 'Loyal'
        when history.orders_count >= 2        then 'Repeat'
        else                                       'One-off'
    end                                       as customer_segment,

    -- Dormant after six months without an order
    coalesce(history.days_since_last_order <= 180, false) as is_active_customer

from customers
left join regions on customers.country = regions.country
left join history on customers.customer_id = history.customer_id
