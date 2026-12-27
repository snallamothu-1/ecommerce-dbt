-- Grain: one row per product, including inactive products and products never sold
select
    product_id,
    product_name,
    initcap(category) as category,
    list_price,
    is_active
from {{ ref('stg_products') }}
