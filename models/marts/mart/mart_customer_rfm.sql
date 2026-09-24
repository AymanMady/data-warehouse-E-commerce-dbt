-- RFM segmentation: one row per customer who has ordered.
--
-- Recency, Frequency and Monetary are each scored 1 to 5 by quintile, so the
-- scores rank customers against each other rather than against a fixed
-- threshold. Recency is measured from the most recent order in the warehouse.

with customers as (

    select * from {{ ref('dim_customer') }}
    where has_ordered

),

scored as (

    select
        customer_sk,
        customer_id,
        full_name,
        email,
        country,
        region,
        customer_segment,
        first_order_date,
        last_order_date,

        days_since_last_order                              as recency_days,
        orders_count                                       as frequency,
        lifetime_revenue                                   as monetary,
        average_order_value,

        -- Fewer days since the last order is better, hence the reversal
        6 - ntile(5) over (order by days_since_last_order) as recency_score,
        ntile(5) over (order by orders_count)              as frequency_score,
        ntile(5) over (order by lifetime_revenue)          as monetary_score

    from customers

)

select
    *,
    recency_score + frequency_score + monetary_score       as rfm_total,
    -- Cast: PostgreSQL will not concatenate integers, and '545' is a label,
    -- not the sum 14
    cast(recency_score as text)
        || cast(frequency_score as text)
        || cast(monetary_score as text)                    as rfm_cell,

    case
        when recency_score >= 4 and frequency_score >= 4 and monetary_score >= 4
            then 'Champion'
        when recency_score >= 4 and frequency_score >= 3
            then 'Loyal'
        when recency_score >= 4 and frequency_score <= 2
            then 'New or occasional'
        when recency_score <= 2 and frequency_score >= 4
            then 'At risk'
        when recency_score <= 2 and frequency_score <= 2
            then 'Lost'
        else 'Needs attention'
    end                                                    as rfm_label

from scored
