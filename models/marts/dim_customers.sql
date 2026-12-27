-- Grain: one row per customer, including customers who have never ordered
select
    customer_id,
    customer_name,
    first_name,
    last_name,
    email,
    city,
    state_code,
    signup_date
from {{ ref('stg_customers') }}
