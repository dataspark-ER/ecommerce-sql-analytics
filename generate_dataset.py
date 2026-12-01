"""Generate a reproducible, realistic synthetic e-commerce SQL practice dataset."""

from __future__ import annotations

import csv
import random
from datetime import date, datetime, timedelta
from pathlib import Path

SEED = 20261130
BASE = Path(__file__).resolve().parent / "data"
START = date(2024, 1, 1)
END = date(2025, 12, 31)

FIRST = ["Aarav", "Isha", "Kabir", "Meera", "Rohan", "Ananya", "Dev", "Priya", "Arjun", "Nila", "Kiran", "Sara", "Vikram", "Diya", "Neel", "Tara"]
LAST = ["Sharma", "Iyer", "Patel", "Rao", "Nair", "Khan", "Das", "Mehta", "Kapoor", "Reddy", "Sen", "Joseph", "Gupta", "Menon"]
CITIES = [("Chennai", "Tamil Nadu"), ("Bengaluru", "Karnataka"), ("Hyderabad", "Telangana"), ("Mumbai", "Maharashtra"), ("Pune", "Maharashtra"), ("Delhi", "Delhi"), ("Kochi", "Kerala"), ("Coimbatore", "Tamil Nadu"), ("Jaipur", "Rajasthan"), ("Kolkata", "West Bengal"), ("Ahmedabad", "Gujarat"), ("Lucknow", "Uttar Pradesh")]
CATEGORIES = {
    "Electronics": [("Audio", 700, 18000), ("Mobile Accessories", 150, 4500), ("Computers", 1500, 85000), ("Smart Home", 500, 12000)],
    "Home & Kitchen": [("Cookware", 300, 9000), ("Storage", 100, 3000), ("Small Appliances", 600, 18000), ("Home Decor", 150, 6000)],
    "Fashion": [("Menswear", 250, 7000), ("Womenswear", 250, 9000), ("Footwear", 400, 11000), ("Accessories", 100, 5000)],
    "Beauty": [("Skincare", 120, 4500), ("Haircare", 100, 3000), ("Personal Care", 80, 2500)],
    "Sports & Outdoors": [("Fitness", 250, 12000), ("Outdoor", 300, 18000), ("Yoga", 150, 5000)],
    "Books": [("Fiction", 100, 1200), ("Learning", 150, 2500), ("Children", 100, 1800)],
}
BRANDS = ["Northstar", "Mango Tree", "Urban Loom", "BluePeak", "Everyday Co", "Cedar & Clay", "Pulse", "Paperplane", "Nova Home", "Good Earthworks", "Stride", "Craftline"]
PAY_METHODS = ["UPI", "Credit Card", "Debit Card", "Net Banking", "Cash on Delivery", "Wallet"]


def write_csv(name: str, header: list[str], rows) -> int:
    path = BASE / f"{name}.csv"
    count = 0
    with path.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(header)
        for row in rows:
            w.writerow(row)
            count += 1
    return count


def random_date(rng: random.Random, start: date, end: date) -> date:
    return start + timedelta(days=rng.randrange((end - start).days + 1))


def main() -> None:
    rng = random.Random(SEED)
    BASE.mkdir(parents=True, exist_ok=True)
    counts = {}

    # 25,000 customers, 1,500 products, 120,000 orders, and roughly 300,000 order lines.
    customers = []
    for i in range(1, 25_001):
        first, last = rng.choice(FIRST), rng.choice(LAST)
        city, state = rng.choice(CITIES)
        joined = random_date(rng, date(2022, 1, 1), END)
        customers.append((i, f"{first} {last}", f"customer{i:06d}@example.com", f"+91-{rng.randint(6000000000, 9999999999)}", city, state, joined.isoformat(), rng.choice(["Standard", "Silver", "Gold", "Platinum"])))
    counts["customers"] = write_csv("customers", ["customer_id", "full_name", "email", "phone", "city", "state", "signup_date", "loyalty_tier"], customers)

    products = []
    product_categories = {}
    for i in range(1, 1_501):
        category = rng.choice(list(CATEGORIES))
        subcategory, low, high = rng.choice(CATEGORIES[category])
        price = round(rng.uniform(low, high), 2)
        products.append((i, f"{rng.choice(BRANDS)} {subcategory} {i:04d}", category, subcategory, rng.choice(BRANDS), price, rng.randint(0, 500), rng.choice(["Active"] * 19 + ["Discontinued"])))
        product_categories[i] = (category, price)
    counts["products"] = write_csv("products", ["product_id", "product_name", "category", "subcategory", "brand", "unit_price", "stock_quantity", "product_status"], products)

    orders = []
    items = []
    payments = []
    returns = []
    order_statuses = ["Delivered"] * 78 + ["Cancelled"] * 7 + ["Returned"] * 6 + ["Shipped"] * 5 + ["Processing"] * 4
    for oid in range(1, 120_001):
        customer_id = rng.randint(1, 25_000)
        order_date = random_date(rng, START, END)
        status = rng.choice(order_statuses)
        ship_days = rng.randint(1, 9)
        shipped = order_date + timedelta(days=rng.randint(1, 3)) if status in ("Delivered", "Returned", "Shipped") else None
        delivered = order_date + timedelta(days=ship_days) if status in ("Delivered", "Returned") else None
        city, state = rng.choice(CITIES)
        chosen_products = rng.sample(range(1, 1_501), rng.choices([1, 2, 3, 4, 5], weights=[35, 35, 19, 8, 3])[0])
        subtotal = 0.0
        order_item_records = []
        for product_id in chosen_products:
            _, price = product_categories[product_id]
            qty = rng.choices([1, 2, 3], weights=[82, 16, 2])[0]
            discount = rng.choice([0, 0, 0, 0.05, 0.10, 0.15, 0.20])
            unit_price = round(price * (1 - discount), 2)
            line_total = round(unit_price * qty, 2)
            subtotal += line_total
            order_item_records.append((len(items) + len(order_item_records) + 1, oid, product_id, qty, round(price, 2), discount, line_total))
        total = round(subtotal + (0 if subtotal >= 999 else 49), 2)
        orders.append((oid, customer_id, order_date.isoformat(), status, city, state, round(0 if subtotal >= 999 else 49, 2), total, shipped.isoformat() if shipped else "", delivered.isoformat() if delivered else ""))
        items.extend(order_item_records)

        pay_status = "Failed" if status == "Cancelled" and rng.random() < 0.35 else "Successful"
        payments.append((oid, oid, random_date(rng, order_date, min(order_date + timedelta(days=2), END)).isoformat(), rng.choice(PAY_METHODS), total, pay_status, f"TXN{oid:09d}"))

        if status == "Returned" or (status == "Delivered" and rng.random() < 0.025):
            return_date = (delivered or order_date) + timedelta(days=rng.randint(1, 20))
            returns.append((len(returns) + 1, oid, rng.choice(chosen_products), return_date.isoformat(), rng.choice(["Damaged", "Wrong item", "Size issue", "Changed mind", "Not as described"]), rng.choice(["Refunded", "Replacement", "Pending"])))

    counts["orders"] = write_csv("orders", ["order_id", "customer_id", "order_date", "order_status", "shipping_city", "shipping_state", "shipping_fee", "order_total", "shipped_date", "delivered_date"], orders)
    counts["order_items"] = write_csv("order_items", ["order_item_id", "order_id", "product_id", "quantity", "list_unit_price", "discount_rate", "line_total"], items)
    counts["payments"] = write_csv("payments", ["payment_id", "order_id", "payment_date", "payment_method", "amount", "payment_status", "transaction_ref"], payments)
    counts["returns"] = write_csv("returns", ["return_id", "order_id", "product_id", "return_date", "return_reason", "resolution"], returns)

    print(f"Generated dataset in {BASE}")
    for table, count in counts.items():
        print(f"{table}: {count:,} rows")
    print(f"Total: {sum(counts.values()):,} rows; seed={SEED}")


if __name__ == "__main__":
    main()
