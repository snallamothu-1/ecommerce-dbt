-- Grain: one row per order that has at least one refund
select
    order_id,
    count(*) as refund_count,
    sum(refund_amount) as total_refund_amount,
    sum(sales_refund_amount) as sales_refund_amount,
    sum(cancellation_refund_amount) as cancellation_refund_amount,
    min(refund_date) as first_refund_date,
    max(refund_date) as last_refund_date
from {{ ref('int_refunds_classified') }}
group by order_id
