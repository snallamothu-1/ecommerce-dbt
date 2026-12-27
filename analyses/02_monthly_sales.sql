-- How did we do each month? The average divides total sales by total orders;
-- averaging the daily averages would give the wrong answer.
select
    report_month,
    sum(order_count) as order_count,
    sum(sales_amount) as sales_amount,
    sum(sales_refund_amount) as sales_refund_amount,
    sum(net_sales_amount) as net_sales_amount,
    round(sum(sales_amount) / nullif(sum(order_count), 0), 2) as average_order_value
from {{ ref('rpt_daily_sales') }}
group by report_month
order by report_month
