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
        discount_amount
    from source

)

select * from cleaned
