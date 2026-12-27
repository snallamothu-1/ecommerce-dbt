-- Grain: one row per order
with arrivals as (

    select order_id, loaded_at from {{ ref('stg_orders') }}
    union all
    select order_id, loaded_at from {{ ref('stg_order_items') }}
    union all
    select order_id, loaded_at from {{ ref('stg_payments') }}
    union all
    select order_id, loaded_at from {{ ref('stg_refunds') }}

)

select
    order_id,
    max(loaded_at) as last_loaded_at
from arrivals
group by order_id
