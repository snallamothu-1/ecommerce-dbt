{% docs __overview__ %}

# E-commerce Sales Reporting

This project turns raw e-commerce data into tested sales reports. All data is synthetic.

## Layers

| Layer | Purpose | Stored as |
|---|---|---|
| Staging | Clean names, types and text values | Views |
| Intermediate | Apply business rules and total each topic per order | Views |
| Marts | Final tables for reporting | Tables |

## Business definitions

| Metric | Definition | Date it counts on |
|---|---|---|
| Sales | Quantity x price minus discounts, for orders that are not cancelled | Order date |
| Sales refunds | Money returned on orders that are not cancelled | Refund date |
| Net sales | Sales minus sales refunds | Each part on its own date |
| Average order value | Sales divided by the number of orders that are not cancelled | Order date |
| Repeat customer | A customer with 2 or more orders that are not cancelled | Lifetime |
| Amount collected | Successful payments only. This is cash, not sales | Payment date |

## Rules to remember

- **Cancelled orders** count as zero sales, so refunds on them do not reduce net sales. They are reported separately as cancellation refunds.
- **Failed payments** stay in the data but collect nothing.
- **Net sales can be negative** on a day when refunds are higher than sales.
- **Refunds are not split between products**, because they are recorded per order.

{% enddocs %}
