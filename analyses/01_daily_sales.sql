-- How did we do each day? Includes days with no sales.
select
    report_date,
    order_count,
    sales_amount,
    sales_refund_amount,
    net_sales_amount
from {{ ref('rpt_daily_sales') }}
order by report_date
