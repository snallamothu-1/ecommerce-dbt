-- Grain: one row per order item
with order_items as (

    select * from {{ ref('stg_order_items') }}

),

orders as (

    select * from {{ ref('stg_orders') }}

),

priced as (

    select
        order_items.order_item_id,
        order_items.order_id,
        order_items.product_id,
        orders.customer_id,
        orders.order_date,
        orders.is_cancelled,
        order_items.quantity,
        order_items.unit_price,
        order_items.quantity * order_items.unit_price as gross_amount,
        order_items.discount_amount,
        order_items.quantity * order_items.unit_price - order_items.discount_amount as line_amount
    from order_items
    inner join orders
        on order_items.order_id = orders.order_id

)

select
    *,
    -- Business rule: cancelled orders count as zero sales
    case when is_cancelled then 0 else quantity end as units_sold,
    case when is_cancelled then 0 else line_amount end as sales_amount
from priced
