-- Returns dates that do not come exactly one day after the previous date in the report.
select
    report_date,
    lag(report_date) over (order by report_date) as previous_date
from {{ ref('rpt_daily_sales') }}
qualify datediff(day, previous_date, report_date) != 1
