-- Returns orders that were refunded more money than was collected.
select
    refunds.order_id,
    refunds.total_refund_amount,
    payments.amount_collected
from {{ ref('int_order_refunds') }} as refunds
left join {{ ref('int_order_payments') }} as payments
    on refunds.order_id = payments.order_id
where refunds.total_refund_amount > coalesce(payments.amount_collected, 0)
