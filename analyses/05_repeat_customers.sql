-- How much do repeat customers bring in compared with everyone else?
select
    case
        when is_repeat_customer then 'Repeat (2+ orders)'
        when order_count = 1 then 'One order'
        else 'No counted orders'
    end as customer_type,
    count(*) as customers,
    sum(order_count) as orders,
    sum(net_sales_amount) as net_sales_amount
from {{ ref('rpt_customer_summary') }}
group by customer_type
order by net_sales_amount desc
