with source as (

    select * from {{ source('ecommerce_raw', 'raw_order_items') }}

),

cleaned as (

    select
        id as order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount_amount,
        to_timestamp_ntz(loaded_at, 'YYYY-MM-DD HH24:MI:SS') as loaded_at
    from source

)

select * from cleaned
