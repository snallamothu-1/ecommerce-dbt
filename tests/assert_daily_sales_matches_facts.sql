-- Returns a row if any total in the daily report differs from fct_orders.
with daily as (

    select
        sum(order_count) as orders,
        sum(sales_amount) as sales,
        sum(sales_refund_amount) as refunds,
        sum(net_sales_amount) as net_sales,
        sum(cancellation_refund_amount) as cancellation_refunds,
        sum(amount_collected) as collected
    from {{ ref('rpt_daily_sales') }}

),

fact as (

    select
        count_if(not is_cancelled) as orders,
        sum(sales_amount) as sales,
        sum(sales_refund_amount) as refunds,
        sum(net_sales_amount) as net_sales,
        sum(cancellation_refund_amount) as cancellation_refunds,
        sum(amount_collected) as collected
    from {{ ref('fct_orders') }}

)

select 'totals differ' as problem
from daily
cross join fact
where daily.orders is distinct from fact.orders
    or daily.sales is distinct from fact.sales
    or daily.refunds is distinct from fact.refunds
    or daily.net_sales is distinct from fact.net_sales
    or daily.cancellation_refunds is distinct from fact.cancellation_refunds
    or daily.collected is distinct from fact.collected
