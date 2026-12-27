with source as (

    select * from {{ source('ecommerce_raw', 'raw_payments') }}

),

cleaned as (

    select
        id as payment_id,
        order_id,
        to_timestamp_ntz(payment_ts, 'YYYY-MM-DD HH24:MI:SS') as attempted_at,
        to_date(payment_ts, 'YYYY-MM-DD HH24:MI:SS') as payment_date,
        lower(trim(method)) as payment_method,
        lower(trim(status)) as payment_status,
        amount as payment_amount,
        to_timestamp_ntz(loaded_at, 'YYYY-MM-DD HH24:MI:SS') as loaded_at
    from source

)

select * from cleaned
