-- Grain: one row per calendar date, from the first to the last day with any activity
with activity as (

    select order_date as activity_date from {{ ref('stg_orders') }}
    union all
    select payment_date from {{ ref('stg_payments') }}
    union all
    select refund_date from {{ ref('stg_refunds') }}

),

bounds as (

    select
        min(activity_date) as first_date,
        max(activity_date) as last_date
    from activity

),

-- 10,000 numbered rows cover about 27 years; the filter below keeps only the dates we need
numbers as (

    select row_number() over (order by seq4()) - 1 as day_number
    from table(generator(rowcount => 10000))

)

select dateadd(day, numbers.day_number, bounds.first_date)::date as calendar_date
from numbers
cross join bounds
where numbers.day_number <= datediff(day, bounds.first_date, bounds.last_date)
