-- Are refunds rising or falling? The percentage compares refunds given in a month with
-- sales made in that month, so some refunds belong to orders from earlier months.
select
    report_month,
    sum(sales_refund_amount) as sales_refund_amount,
    sum(cancellation_refund_amount) as cancellation_refund_amount,
    round(100 * sum(sales_refund_amount) / nullif(sum(sales_amount), 0), 1) as refunds_percent_of_sales
from {{ ref('rpt_daily_sales') }}
group by report_month
order by report_month
