{#
  Pretends that a loading tool delivered a second batch, by changing the raw tables:
    - a new order (1151) from customer 40, who had never ordered
    - order 1139 moves from shipped to completed
    - a late refund for order 1002, which was placed in July
  Run:   dbt run-operation simulate_new_data
  Undo:  dbt seed, then dbt build --full-refresh
#}
{% macro simulate_new_data() %}
    {% if target.name != 'dev' %}
        {{ exceptions.raise_compiler_error("simulate_new_data only runs on the dev target") }}
    {% endif %}

    {% set raw = target.database ~ '.' ~ target.schema ~ '_raw' %}
    {% set loaded_at = '2026-10-15 02:00:00' %}

    {% set existing = run_query("select count(*) from " ~ raw ~ ".raw_orders where id = 1151") %}
    {% if execute and existing.columns[0].values()[0] > 0 %}
        {{ exceptions.raise_compiler_error("The second batch is already loaded. Run dbt seed to reset first.") }}
    {% endif %}

    {% set statements = [
        "begin",
        "insert into " ~ raw ~ ".raw_orders (id, customer_id, order_ts, status, order_total, updated_at, loaded_at)
         values (1151, 40, '2026-10-14 10:00:00', 'placed', 49.99, '2026-10-14 10:00:00', '" ~ loaded_at ~ "')",
        "insert into " ~ raw ~ ".raw_order_items (id, order_id, product_id, quantity, unit_price, discount_amount, loaded_at)
         values (315, 1151, 101, 1, 24.99, 0, '" ~ loaded_at ~ "'), (316, 1151, 105, 2, 12.50, 0, '" ~ loaded_at ~ "')",
        "insert into " ~ raw ~ ".raw_payments (id, order_id, payment_ts, method, status, amount, loaded_at)
         values (5176, 1151, '2026-10-14 10:03:00', 'paypal', 'success', 49.99, '" ~ loaded_at ~ "')",
        "update " ~ raw ~ ".raw_orders set status = 'completed', updated_at = '2026-10-14 09:00:00', loaded_at = '" ~ loaded_at ~ "'
         where id = 1139",
        "insert into " ~ raw ~ ".raw_refunds (id, order_id, refund_ts, amount, reason, loaded_at)
         values (7026, 1002, '2026-10-10 15:00:00', 5.00, 'late_delivery', '" ~ loaded_at ~ "')",
        "commit"
    ] %}
    {% for statement in statements %}
        {% do run_query(statement) %}
    {% endfor %}
    {{ log("Second batch loaded: 1 new order, 1 updated order, 1 late refund", info=True) }}
{% endmacro %}
