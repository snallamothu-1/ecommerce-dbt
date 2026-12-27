-- Which five products sell the most? Sales are before refunds.
select
    products.product_name,
    products.category,
    sum(items.units_sold) as units_sold,
    sum(items.sales_amount) as sales_amount
from {{ ref('fct_order_items') }} as items
inner join {{ ref('dim_products') }} as products
    on items.product_id = products.product_id
group by products.product_id, products.product_name, products.category
order by sales_amount desc
limit 5
