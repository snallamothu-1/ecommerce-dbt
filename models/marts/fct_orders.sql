{{
    config(
        materialized='incremental',
        unique_key='order_id',
        incremental_strategy='merge',
        on_schema_change='fail'
    )
}}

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

),

load_times as (

    select * from {{ ref('int_order_load_times') }}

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
    orders.updated_at,
    load_times.last_loaded_at
from orders
inner join load_times
    on orders.order_id = load_times.order_id
left join items
    on orders.order_id = items.order_id
left join payments
    on orders.order_id = payments.order_id
left join refunds
    on orders.order_id = refunds.order_id

{% if is_incremental() %}
-- Reprocess an order when its order, items, payments or refunds arrived in or after the latest
-- batch we have. Using >= repeats that batch safely, because merge updates rows by order_id.
where load_times.last_loaded_at >= (
    select coalesce(max(last_loaded_at), '1900-01-01'::timestamp_ntz) from {{ this }}
)
{% endif %}
