-- Returns orders whose sales differ between the two fact tables, or that exist in only one.
with item_sales as (

    select
        order_id,
        sum(sales_amount) as sales_amount
    from {{ ref('fct_order_items') }}
    group by order_id

)

select
    coalesce(orders.order_id, item_sales.order_id) as order_id,
    orders.sales_amount as order_sales,
    item_sales.sales_amount as item_sales
from {{ ref('fct_orders') }} as orders
full outer join item_sales
    on orders.order_id = item_sales.order_id
where orders.sales_amount is distinct from item_sales.sales_amount
