with source as (

    select * from {{ source('ecommerce_raw', 'raw_orders') }}

),

cleaned as (

    select
        id as order_id,
        customer_id,
        to_timestamp_ntz(order_ts, 'YYYY-MM-DD HH24:MI:SS') as ordered_at,
        to_date(order_ts, 'YYYY-MM-DD HH24:MI:SS') as order_date,
        lower(trim(status)) as order_status,
        lower(trim(status)) = 'cancelled' as is_cancelled,
        order_total,
        to_timestamp_ntz(updated_at, 'YYYY-MM-DD HH24:MI:SS') as updated_at,
        to_timestamp_ntz(loaded_at, 'YYYY-MM-DD HH24:MI:SS') as loaded_at
    from source

)

select * from cleaned
