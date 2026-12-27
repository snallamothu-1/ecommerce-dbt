with source as (

    select * from {{ source('ecommerce_raw', 'raw_customers') }}

),

cleaned as (

    select
        id as customer_id,
        trim(first_name) as first_name,
        trim(last_name) as last_name,
        trim(first_name) || ' ' || trim(last_name) as customer_name,
        lower(trim(email)) as email,
        trim(city) as city,
        upper(trim(state)) as state_code,
        to_date(signup_date, 'YYYY-MM-DD') as signup_date
    from source

)

select * from cleaned
