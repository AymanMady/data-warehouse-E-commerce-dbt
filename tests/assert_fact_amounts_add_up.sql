-- net = gross - discount, the discount never exceeds the line, and the gross
-- amount matches quantity x unit_price.

select
    sales_key,
    quantity,
    unit_price,
    discount_rate,
    gross_amount,
    discount_amount,
    net_amount

from {{ ref('fact_sales') }}

where abs(net_amount - (gross_amount - discount_amount)) > 0.005
   or discount_amount > gross_amount
   or abs(gross_amount - round(quantity * unit_price, 2)) > 0.005
