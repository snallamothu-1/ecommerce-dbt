-- Grain: one row per calendar date, including dates with no orders
with calendar as (

    select * from {{ ref('int_calendar_dates') }}

),

-- Each source is reduced to one row per date before joining
daily_orders as (

    select
        order_date,
        count_if(not is_cancelled) as order_count,
        count_if(is_cancelled) as cancelled_order_count,
        sum(sales_amount) as sales_amount
    from {{ ref('fct_orders') }}
    group by order_date

),

daily_units as (

    select
        order_date,
        sum(units_sold) as units_sold
    from {{ ref('fct_order_items') }}
    group by order_date

),

daily_refunds as (

    select
        refund_date,
        sum(sales_refund_amount) as sales_refund_amount,
        sum(cancellation_refund_amount) as cancellation_refund_amount
    from {{ ref('int_refunds_classified') }}
    group by refund_date

),

daily_payments as (

    select
        payment_date,
        sum(payment_amount) as amount_collected
    from {{ ref('stg_payments') }}
    where payment_status = 'success'
    group by payment_date

)

select
    calendar.calendar_date as report_date,
    date_trunc('month', calendar.calendar_date)::date as report_month,
    coalesce(daily_orders.order_count, 0) as order_count,
    coalesce(daily_orders.cancelled_order_count, 0) as cancelled_order_count,
    coalesce(daily_units.units_sold, 0) as units_sold,
    coalesce(daily_orders.sales_amount, 0) as sales_amount,
    coalesce(daily_refunds.sales_refund_amount, 0) as sales_refund_amount,
    coalesce(daily_orders.sales_amount, 0) - coalesce(daily_refunds.sales_refund_amount, 0) as net_sales_amount,
    -- nullif avoids dividing by zero; with no orders there is no average, so the result is null
    round(daily_orders.sales_amount / nullif(daily_orders.order_count, 0), 2) as average_order_value,
    coalesce(daily_payments.amount_collected, 0) as amount_collected,
    coalesce(daily_refunds.cancellation_refund_amount, 0) as cancellation_refund_amount
from calendar
left join daily_orders
    on calendar.calendar_date = daily_orders.order_date
left join daily_units
    on calendar.calendar_date = daily_units.order_date
left join daily_refunds
    on calendar.calendar_date = daily_refunds.refund_date
left join daily_payments
    on calendar.calendar_date = daily_payments.payment_date
