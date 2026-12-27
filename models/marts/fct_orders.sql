-- Grain: one row per order, including cancelled orders
with orders as (

    select * from {{ ref('stg_orders') }}

),

items as (

    select * from {{ ref('int_order_item_totals') }}

),

payments as (

    select * from {{ ref('int_order_payments') }}

),

refunds as (

    select * from {{ ref('int_order_refunds') }}

)

-- Every table joined here has at most one row per order, so no rows are duplicated.
-- Left joins keep orders with no payments or refunds; coalesce turns their nulls into 0.
select
    orders.order_id,
    orders.customer_id,
    orders.ordered_at,
    orders.order_date,
    orders.order_status,
    orders.is_cancelled,
    coalesce(items.item_count, 0) as item_count,
    coalesce(items.total_quantity, 0) as total_quantity,
    orders.order_total,
    coalesce(items.sales_amount, 0) as sales_amount,
    coalesce(refunds.sales_refund_amount, 0) as sales_refund_amount,
    coalesce(items.sales_amount, 0) - coalesce(refunds.sales_refund_amount, 0) as net_sales_amount,
    coalesce(refunds.cancellation_refund_amount, 0) as cancellation_refund_amount,
    coalesce(payments.amount_collected, 0) as amount_collected,
    coalesce(payments.payment_attempt_count, 0) as payment_attempt_count,
    coalesce(payments.failed_payment_count, 0) as failed_payment_count,
    orders.updated_at
from orders
left join items
    on orders.order_id = items.order_id
left join payments
    on orders.order_id = payments.order_id
left join refunds
    on orders.order_id = refunds.order_id
