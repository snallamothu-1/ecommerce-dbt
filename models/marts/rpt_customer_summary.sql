-- Grain: one row per customer, including customers who have never ordered
with customers as (

    select * from {{ ref('dim_customers') }}

),

customer_orders as (

    select
        customer_id,
        count_if(not is_cancelled) as order_count,
        count_if(is_cancelled) as cancelled_order_count,
        sum(sales_amount) as sales_amount,
        sum(sales_refund_amount) as sales_refund_amount,
        sum(net_sales_amount) as net_sales_amount,
        min(case when not is_cancelled then order_date end) as first_order_date,
        max(case when not is_cancelled then order_date end) as last_order_date
    from {{ ref('fct_orders') }}
    group by customer_id

)

select
    customers.customer_id,
    customers.customer_name,
    customers.city,
    customers.state_code,
    customers.signup_date,
    coalesce(customer_orders.order_count, 0) as order_count,
    coalesce(customer_orders.cancelled_order_count, 0) as cancelled_order_count,
    coalesce(customer_orders.sales_amount, 0) as sales_amount,
    coalesce(customer_orders.sales_refund_amount, 0) as sales_refund_amount,
    coalesce(customer_orders.net_sales_amount, 0) as net_sales_amount,
    round(customer_orders.sales_amount / nullif(customer_orders.order_count, 0), 2) as average_order_value,
    customer_orders.first_order_date,
    customer_orders.last_order_date,
    coalesce(customer_orders.order_count, 0) >= 2 as is_repeat_customer
from customers
left join customer_orders
    on customers.customer_id = customer_orders.customer_id
