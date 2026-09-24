-- Nothing is sold tomorrow. A future date usually means a date parsed with the
-- wrong format: 03/04 read as 3 April instead of 4 March.

select
    fact_sales.order_id,
    dim_date.date_day

from {{ ref('fact_sales') }} as fact_sales
inner join {{ ref('dim_date') }} as dim_date
    on fact_sales.date_key = dim_date.date_key

where dim_date.date_day > current_date
