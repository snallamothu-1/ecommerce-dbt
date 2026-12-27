-- Grain: one row per order
select
    order_id,
    count(*) as item_count,
    sum(quantity) as total_quantity,
    sum(gross_amount) as gross_amount,
    sum(discount_amount) as discount_amount,
    sum(line_amount) as items_total,
    sum(sales_amount) as sales_amount
from {{ ref('int_order_items_priced') }}
group by order_id
