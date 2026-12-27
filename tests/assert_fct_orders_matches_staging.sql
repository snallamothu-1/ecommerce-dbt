-- Returns a row if refunds or collected payments in fct_orders differ from the staging totals.
with fact as (

    select
        sum(sales_refund_amount + cancellation_refund_amount) as refunds,
        sum(amount_collected) as collected
    from {{ ref('fct_orders') }}

),

staging as (

    select
        (select sum(refund_amount) from {{ ref('stg_refunds') }}) as refunds,
        (select sum(payment_amount) from {{ ref('stg_payments') }} where payment_status = 'success') as collected

)

select
    fact.refunds as fact_refunds,
    staging.refunds as staging_refunds,
    fact.collected as fact_collected,
    staging.collected as staging_collected
from fact
cross join staging
where fact.refunds is distinct from staging.refunds
    or fact.collected is distinct from staging.collected
