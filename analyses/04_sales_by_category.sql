-- What share of sales does each category bring in? Sales are before refunds.
select
    products.category,
    sum(items.units_sold) as units_sold,
    sum(items.sales_amount) as sales_amount,
    round(100 * sum(items.sales_amount) / sum(sum(items.sales_amount)) over (), 1) as percent_of_sales
from {{ ref('fct_order_items') }} as items
inner join {{ ref('dim_products') }} as products
    on items.product_id = products.product_id
group by products.category
order by sales_amount desc
