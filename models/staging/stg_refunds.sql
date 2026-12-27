with source as (

    select * from {{ source('ecommerce_raw', 'raw_refunds') }}

),

cleaned as (

    select
        id as refund_id,
        order_id,
        to_timestamp_ntz(refund_ts, 'YYYY-MM-DD HH24:MI:SS') as refunded_at,
        to_date(refund_ts, 'YYYY-MM-DD HH24:MI:SS') as refund_date,
        amount as refund_amount,
        lower(trim(reason)) as refund_reason,
        to_timestamp_ntz(loaded_at, 'YYYY-MM-DD HH24:MI:SS') as loaded_at
    from source

)

select * from cleaned
