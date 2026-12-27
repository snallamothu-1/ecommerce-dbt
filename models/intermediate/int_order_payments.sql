-- Grain: one row per order that has at least one payment attempt
select
    order_id,
    count(*) as payment_attempt_count,
    count_if(payment_status = 'success') as successful_payment_count,
    count_if(payment_status = 'failed') as failed_payment_count,
    -- Business rule: failed payments collect nothing
    sum(case when payment_status = 'success' then payment_amount else 0 end) as amount_collected
from {{ ref('stg_payments') }}
group by order_id
