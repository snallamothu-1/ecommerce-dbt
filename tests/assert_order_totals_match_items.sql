-- Returns orders whose recorded total differs from the sum of their items.
-- The test passes when no rows come back. The left join also catches orders with no items.
select
    orders.order_id,
    orders.order_total,
    items.items_total
from {{ ref('stg_orders') }} as orders
left join {{ ref('int_order_item_totals') }} as items
    on orders.order_id = items.order_id
where orders.order_total != coalesce(items.items_total, 0)
