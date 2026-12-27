with source as (

    select * from {{ source('ecommerce_raw', 'raw_products') }}

),

cleaned as (

    select
        id as product_id,
        trim(name) as product_name,
        lower(trim(category)) as category,
        list_price,
        to_boolean(is_active) as is_active
    from source

)

select * from cleaned
