-- Grain: one row per refund
with refunds as (

    select * from {{ ref('stg_refunds') }}

),

orders as (

    select * from {{ ref('stg_orders') }}

)

select
    refunds.refund_id,
    refunds.order_id,
    refunds.refunded_at,
    refunds.refund_date,
    refunds.refund_reason,
    refunds.refund_amount,
    -- Business rule: only refunds on orders that counted as sales reduce net sales
    case when orders.is_cancelled then 0 else refunds.refund_amount end as sales_refund_amount,
    case when orders.is_cancelled then refunds.refund_amount else 0 end as cancellation_refund_amount
from refunds
inner join orders
    on refunds.order_id = orders.order_id
