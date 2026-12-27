"""Create the synthetic e-commerce CSVs in seeds/.

The fixed random seed means every run produces exactly the same files.
Values are deliberately a little messy (mixed case, stray spaces) so that the
staging models have something real to clean. All people are invented.
"""
import csv
import random
from datetime import date, datetime, time, timedelta
from decimal import ROUND_HALF_UP, Decimal
from pathlib import Path

R = random.Random(42)
OUT = Path(__file__).resolve().parent.parent / "seeds"
START, END = date(2026, 7, 1), date(2026, 9, 30)
# No orders are created on these dates, so the daily report must fill the gaps.
ZERO_SALES_DATES = {date(2026, 7, 4), date(2026, 7, 19), date(2026, 8, 9),
                    date(2026, 8, 23), date(2026, 9, 7)}

# When this first batch "arrived". Loading tools normally add this to every row.
LOADED_AT = "2026-10-14 02:00:00"


def money(x):
    return Decimal(x).quantize(Decimal("0.01"), ROUND_HALF_UP)


def messy(text):
    return R.choice([text, text, text, text.upper(), text.capitalize(), f" {text} "])


def ts(value):
    return value.strftime("%Y-%m-%d %H:%M:%S")


def stamp(rows):
    return [row + [LOADED_AT] for row in rows]


def write(name, header, rows):
    with open(OUT / f"{name}.csv", "w", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(header)
        writer.writerows(rows)
    print(f"{name}: {len(rows)} rows")


# --- customers -------------------------------------------------------------
FIRST = ["Ava", "Liam", "Maya", "Noah", "Zoe", "Ethan", "Isla", "Omar", "Priya", "Lucas"]
LAST = ["Carter", "Nguyen", "Patel", "Garcia", "Kim", "Brooks", "Silva", "Ali"]
CITIES = [("Austin", "TX"), ("Seattle", "WA"), ("Chicago", "IL"), ("Denver", "CO"),
          ("Boston", "MA"), ("Atlanta", "GA")]
names = R.sample([(f, l) for f in FIRST for l in LAST], 40)
customers = []
for i, (first, last) in enumerate(names, start=1):
    city, state = R.choice(CITIES)
    email = f"{first}.{last}@example.com"
    signup = date(2026, 1, 1) + timedelta(days=R.randrange(180))
    customers.append([i, first, last, R.choice([email, email.lower(), email.upper()]),
                      city, R.choice([state, state, state.lower()]), signup])

# --- products --------------------------------------------------------------
PRODUCTS = [
    ("Wireless Mouse", "electronics", "24.99"), ("Mechanical Keyboard", "electronics", "79.99"),
    ("USB-C Hub", "electronics", "39.50"), ("Noise Cancelling Headphones", "electronics", "149.00"),
    ("Ceramic Mug", "home & kitchen", "12.50"), ("Chef Knife", "home & kitchen", "45.00"),
    ("Cutting Board", "home & kitchen", "28.75"), ("Cotton T-Shirt", "clothing", "18.00"),
    ("Hooded Sweatshirt", "clothing", "48.00"), ("Running Socks", "clothing", "9.99"),
    ("Yoga Mat", "sports", "32.00"), ("Water Bottle", "sports", "21.25"),
    ("Resistance Bands", "sports", "15.99"), ("Notebook Set", "office", "11.49"),
    ("Desk Lamp", "office", "36.00"),
]
products = [[100 + i, name, messy(cat), price, "true" if i != 15 else "false"]
            for i, (name, cat, price) in enumerate(PRODUCTS, start=1)]
SELLABLE = products[:14]  # product 115 is inactive and never sold

# --- orders and everything that hangs off them -----------------------------
days = [START + timedelta(days=n) for n in range((END - START).days + 1)]
days = [d for d in days if d not in ZERO_SALES_DATES]
order_days = sorted(days + R.choices(days, k=150 - len(days)))
# Customers 38-40 never order; 31-37 order exactly once; 1-30 share the rest.
buyers = list(range(1, 38)) + R.choices(range(1, 31), k=150 - 37)
R.shuffle(buyers)
cancelled = set(R.sample(range(20, 135), 12))
cancelled_order = sorted(cancelled)

orders, items, payments, refunds = [], [], [], []


def add_payment(order_id, when, status, amount):
    method = messy(R.choice(["credit_card", "paypal", "gift_card"]))
    payments.append([5001 + len(payments), order_id, ts(when), method, messy(status), amount])


def add_refund(order_id, when, amount, reason):
    refunds.append([7001 + len(refunds), order_id, ts(when), amount, reason])


for n in range(150):
    order_id = 1001 + n
    ordered = datetime.combine(order_days[n], time(R.randrange(8, 21), R.randrange(60), R.randrange(60)))

    total = Decimal(0)
    for product in R.sample(SELLABLE, R.choices([1, 2, 3, 4], [35, 35, 20, 10])[0]):
        qty, price = R.choices([1, 2, 3], [70, 20, 10])[0], Decimal(product[3])
        discount = money(qty * price * Decimal("0.10")) if R.random() < 0.2 else money(0)
        items.append([len(items) + 1, order_id, product[0], qty, price, discount])
        total += qty * price - discount
    total = money(total)

    paid_at = ordered + timedelta(minutes=R.randrange(1, 10))
    if n in cancelled:
        status, updated = "cancelled", ordered + timedelta(hours=R.randrange(2, 30))
        case = cancelled_order.index(n) % 3
        if case == 0:      # payment never went through
            add_payment(order_id, paid_at, "failed", total)
        elif case == 1:    # paid, then cancelled and given all the money back
            add_payment(order_id, paid_at, "success", total)
            add_refund(order_id, updated, total, "order_cancelled")
        # case 2: cancelled before any payment attempt
    else:
        status, age = ("placed", 0) if n >= 146 else ("shipped", 1) if n >= 138 else ("completed", 5)
        updated = ordered + timedelta(days=age, hours=1)
        if R.random() < 0.12:
            add_payment(order_id, paid_at, "failed", total)
            paid_at += timedelta(minutes=5)
        if R.random() < 0.15:  # split across two payments
            first = money(total * Decimal("0.4"))
            add_payment(order_id, paid_at, "success", first)
            add_payment(order_id, paid_at + timedelta(minutes=1), "success", total - first)
        else:
            add_payment(order_id, paid_at, "success", total)

        if status == "completed" and n % 9 == 0:
            when = ordered + timedelta(days=R.randrange(6, 25), hours=2)
            if n % 27 == 0:    # full refund
                add_refund(order_id, when, total, "damaged")
            elif n % 18 == 0:  # two partial refunds
                add_refund(order_id, when, money(total * Decimal("0.2")), "late_delivery")
                add_refund(order_id, when + timedelta(days=4), money(total * Decimal("0.3")), "not_as_described")
            else:              # one partial refund
                add_refund(order_id, when, money(total * Decimal("0.25")), "changed_mind")

    orders.append([order_id, buyers[n], ts(ordered), messy(status), total, ts(updated)])

write("raw_customers", ["id", "first_name", "last_name", "email", "city", "state", "signup_date"], customers)
write("raw_products", ["id", "name", "category", "list_price", "is_active"], products)
write("raw_orders", ["id", "customer_id", "order_ts", "status", "order_total", "updated_at", "loaded_at"], stamp(orders))
write("raw_order_items", ["id", "order_id", "product_id", "quantity", "unit_price", "discount_amount", "loaded_at"], stamp(items))
write("raw_payments", ["id", "order_id", "payment_ts", "method", "status", "amount", "loaded_at"], stamp(payments))
write("raw_refunds", ["id", "order_id", "refund_ts", "amount", "reason", "loaded_at"], stamp(refunds))
