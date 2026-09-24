-- One row per day, generated rather than sourced.
--
-- A calendar table turns "revenue per quarter" or "weekends only" into a join,
-- and it can show days with no sales at all - which a date function cannot.
-- The range comes from vars in dbt_project.yml and is wider than the data on
-- purpose.

{{ config(materialized='table') }}

with spine as (

    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('" ~ var('date_start') ~ "' as date)",
        end_date="cast('" ~ var('date_end') ~ "' as date)"
    ) }}

),

calendar as (

    select cast(date_day as date) as date_day
    from spine

)

select
    cast(to_char(date_day, 'YYYYMMDD') as integer)   as date_key,
    date_day,

    cast(extract(year from date_day) as integer)     as year_number,
    cast(extract(quarter from date_day) as integer)  as quarter_number,
    'Q' || extract(quarter from date_day)            as quarter_name,
    cast(extract(month from date_day) as integer)    as month_number,
    btrim(to_char(date_day, 'Month'))                as month_name,
    to_char(date_day, 'YYYY-MM')                     as year_month,
    cast(extract(week from date_day) as integer)     as iso_week_number,
    cast(extract(day from date_day) as integer)      as day_of_month,
    -- ISO: Monday = 1, Sunday = 7
    cast(extract(isodow from date_day) as integer)   as day_of_week,
    btrim(to_char(date_day, 'Day'))                  as day_name,
    extract(isodow from date_day) in (6, 7)          as is_weekend,

    cast(date_trunc('month', date_day) as date)      as month_start_date,
    cast(date_trunc('month', date_day) + interval '1 month - 1 day' as date) as month_end_date,
    cast(date_trunc('quarter', date_day) as date)    as quarter_start_date,
    cast(date_trunc('year', date_day) as date)       as year_start_date,

    extract(month from date_day) in (11, 12)         as is_holiday_season

from calendar
