-- Grain: one row per order item
select
    order_item_id,
    order_id,
    product_id,
    customer_id,
    order_date,
    is_cancelled,
    quantity,
    unit_price,
    gross_amount,
    discount_amount,
    line_amount,
    units_sold,
    sales_amount
from {{ ref('int_order_items_priced') }}
