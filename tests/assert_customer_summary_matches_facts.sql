-- Returns a row if any total in the customer report differs from fct_orders.
with summary as (

    select
        sum(order_count) as orders,
        sum(sales_amount) as sales,
        sum(net_sales_amount) as net_sales
    from {{ ref('rpt_customer_summary') }}

),

fact as (

    select
        count_if(not is_cancelled) as orders,
        sum(sales_amount) as sales,
        sum(net_sales_amount) as net_sales
    from {{ ref('fct_orders') }}

)

select 'totals differ' as problem
from summary
cross join fact
where summary.orders is distinct from fact.orders
    or summary.sales is distinct from fact.sales
    or summary.net_sales is distinct from fact.net_sales
