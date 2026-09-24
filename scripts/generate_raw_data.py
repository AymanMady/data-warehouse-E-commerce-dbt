"""Generate the raw CSV files in data/raw/.

Five files, one per source table. Orders are split into a header file and a
line file, because that is the grain the fact table needs.

Defects are injected on purpose - duplicates, three date formats, prices
written "89,90 EUR", impossible quantities, orphan rows - otherwise the
staging layer would have nothing to clean and the tests nothing to catch.

Standard library only, so it runs before `pip install`.

    python scripts/generate_raw_data.py
"""

import csv
import random
from datetime import date, timedelta
from pathlib import Path

RAW_DIR = Path(__file__).resolve().parents[1] / "data" / "raw"

# Fixed seed: two runs produce identical files
random.seed(2024)

START_DAY = date(2024, 1, 1)
END_DAY = date(2026, 6, 30)

N_CUSTOMERS = 300
N_ORDERS = 2200

FIRST_NAMES = ["Amina", "Lucas", "Fatou", "Hugo", "Sofia", "Karim", "Lea", "Yanis",
               "Chloe", "Mehdi", "Ines", "Noah", "Sarah", "Adam", "Nour", "Gabriel",
               "Lina", "Rayan", "Emma", "Ilyes", "Jade", "Samir", "Alice", "Omar",
               "Maya", "Younes", "Zineb", "Theo", "Aya", "Marwan"]
LAST_NAMES = ["Diallo", "Martin", "Ben Ali", "Dubois", "Rossi", "Haddad", "Bernard",
              "Moreau", "Silva", "Traore", "Lefevre", "Nakamura", "Garcia", "Petit",
              "Ould Ahmed", "Keita", "Sy", "Cherif", "Lambert", "Fontaine"]
PLACES = [("Paris", "France"), ("Lyon", "France"), ("Marseille", "France"),
          ("Tunis", "Tunisia"), ("Casablanca", "Morocco"), ("Dakar", "Senegal"),
          ("Nouakchott", "Mauritania"), ("Brussels", "Belgium"),
          ("Geneva", "Switzerland"), ("Montreal", "Canada")]

CATEGORIES = {
    "Peripherals": [("Mechanical keyboard", 89.90), ("Wireless mouse", 34.50),
                    ("HD webcam", 59.90), ("Docking station", 179.00),
                    ("Ergonomic keyboard", 119.00), ("Trackball mouse", 64.90),
                    ("Numeric keypad", 22.90), ("Graphics tablet", 149.00)],
    "Audio": [("Headphones", 129.00), ("Bluetooth speaker", 74.99),
              ("USB microphone", 99.00), ("Studio headphones", 219.00),
              ("Earbuds", 89.00), ("Soundbar", 159.00), ("Audio interface", 189.00)],
    "Monitors": [("24-inch monitor", 159.00), ("27-inch monitor", 249.00),
                 ("34-inch monitor", 519.00), ("4K monitor", 429.00),
                 ("Portable monitor", 229.00), ("Monitor arm", 79.90)],
    "Storage": [("SSD 1TB", 109.00), ("SSD 2TB", 189.00), ("SSD 4TB", 349.00),
                ("USB stick 128GB", 19.90), ("External HDD 4TB", 119.00),
                ("NAS 2-bay", 329.00), ("SD card 256GB", 39.90)],
    "Accessories": [("USB-C hub", 39.90), ("Laptop stand", 44.00), ("XL mouse pad", 24.90),
                    ("65W charger", 49.90), ("Desk lamp", 54.90), ("Cable kit", 17.90),
                    ("Laptop sleeve", 29.90), ("Webcam cover", 6.90)],
    "Furniture": [("Ergonomic chair", 329.00), ("Standing desk", 599.00),
                  ("Footrest", 39.00), ("Desk drawer unit", 149.00),
                  ("Monitor riser", 34.90)],
    "Networking": [("Wi-Fi 6 router", 129.00), ("Mesh Wi-Fi 3-pack", 279.00),
                   ("Gigabit switch", 44.90), ("USB-C ethernet adapter", 24.90),
                   ("Powerline kit", 79.00)],
}

STORES = [
    ("Online FR", "online", "Paris", "France"),
    ("Online BE", "online", "Brussels", "Belgium"),
    ("Online MA", "online", "Casablanca", "Morocco"),
    ("Paris Opera", "retail", "Paris", "France"),
    ("Paris La Defense", "retail", "Paris", "France"),
    ("Lyon Part-Dieu", "retail", "Lyon", "France"),
    ("Marseille Prado", "retail", "Marseille", "France"),
    ("Tunis Lac", "retail", "Tunis", "Tunisia"),
    ("Casablanca Anfa", "retail", "Casablanca", "Morocco"),
    ("Dakar Plateau", "retail", "Dakar", "Senegal"),
    ("Nouakchott Centre", "retail", "Nouakchott", "Mauritania"),
    ("Geneva Rive", "retail", "Geneva", "Switzerland"),
]

# Weighted: mostly real revenue, with enough cancelled and returned orders to
# make the revenue rule worth testing
STATUSES = ["delivered"] * 62 + ["shipped"] * 18 + ["pending"] * 10 \
           + ["cancelled"] * 6 + ["returned"] * 4
PAYMENT_METHODS = ["card"] * 60 + ["paypal"] * 22 + ["transfer"] * 12 + ["cash"] * 6

defects = {}


def defect(name, count=1):
    """Count an injected defect so the script can report what it did."""
    defects[name] = defects.get(name, 0) + count


def messy_case(value):
    """Make capitalisation and spacing inconsistent, like a sloppy export."""
    roll = random.random()
    if roll < 0.10:
        defect("UPPERCASE or padded text")
        return value.upper()
    if roll < 0.18:
        defect("UPPERCASE or padded text")
        return f"  {value} "
    if roll < 0.24:
        defect("UPPERCASE or padded text")
        return value.lower()
    return value


def messy_date(day):
    """Mix three date formats, which is what real exports do."""
    roll = random.random()
    if roll < 0.72:
        return day.isoformat()           # 2025-03-15
    if roll < 0.90:
        defect("non-ISO date format")
        return day.strftime("%d/%m/%Y")  # 15/03/2025
    defect("non-ISO date format")
    return day.strftime("%d-%m-%Y")      # 15-03-2025


def messy_amount(value):
    """Write a price the way three different systems would."""
    roll = random.random()
    if roll < 0.12:
        defect("price written '89,90 EUR'")
        return f"{value:.2f} EUR".replace(".", ",")
    if roll < 0.24:
        defect("price with a comma decimal separator")
        return f"{value:.2f}".replace(".", ",")
    return f"{value:.2f}"


def seasonal_day():
    """Pick a day, with more orders late in the year and more as time passes.

    A flat random date would make every month look the same.
    """
    span = (END_DAY - START_DAY).days
    while True:
        day = START_DAY + timedelta(days=random.randint(0, span))
        weight = 1.0
        if day.month in (11, 12):
            weight *= 1.9                       # end-of-year peak
        elif day.month in (7, 8):
            weight *= 0.75                      # summer dip
        weight *= 1.0 + 0.45 * ((day - START_DAY).days / span)   # steady growth
        if random.random() < weight / 1.9:
            return day


def make_customers():
    customers = []
    for customer_id in range(1, N_CUSTOMERS + 1):
        first, last = random.choice(FIRST_NAMES), random.choice(LAST_NAMES)
        city, country = random.choice(PLACES)
        email = f"{first}.{last}.{customer_id}@example.com".replace(" ", "").lower()
        if random.random() < 0.10:
            defect("UPPERCASE email hiding a duplicate")
            email = email.upper()
        if random.random() < 0.06:
            defect("missing country")
            country = ""
        customers.append({
            "customer_id": customer_id,
            "first_name": messy_case(first),
            "last_name": messy_case(last),
            "email": email,
            "city": city,
            "country": country,
            "signup_date": messy_date(START_DAY - timedelta(days=random.randint(0, 900))),
        })

    # Exact duplicate rows
    duplicates = [dict(row) for row in random.sample(customers, 6)]
    defect("duplicate customer row", len(duplicates))
    customers += duplicates

    # Same customer_id twice: the later row wins
    for row in random.sample(customers[:N_CUSTOMERS], 4):
        moved = dict(row)
        moved["city"], moved["country"] = "Lille", "France"
        moved["signup_date"] = (START_DAY + timedelta(days=30)).isoformat()
        customers.append(moved)
        defect("same customer_id, conflicting rows")

    # No email: unusable, email is the business key
    customers.append({
        "customer_id": 9001, "first_name": "Test", "last_name": "Anonymous",
        "email": "", "city": "Paris", "country": "France",
        "signup_date": "2024-01-01",
    })
    defect("customer without an email")

    random.shuffle(customers)
    return customers


def make_products():
    products, product_id = [], 1
    for category, items in CATEGORIES.items():
        for name, price in items:
            products.append({
                "product_id": product_id,
                "product_name": name,
                "category": messy_case(category),
                "unit_price": messy_amount(price),
                # The same boolean, written five ways
                "is_active": random.choice(["true", "TRUE", "1", "yes", "Y"])
                             if random.random() > 0.08 else random.choice(["false", "0", "no"]),
            })
            product_id += 1

    products.append({
        "product_id": 9999, "product_name": "Ghost product", "category": "Unknown",
        "unit_price": "-10.00", "is_active": "true",
    })
    defect("product with a negative price")

    duplicate = dict(products[3])
    products.append(duplicate)
    defect("duplicate product row")

    return products


def make_stores():
    stores = []
    for store_id, (name, channel, city, country) in enumerate(STORES, start=1):
        stores.append({
            "store_id": store_id,
            "store_name": name,
            "channel": messy_case(channel),
            "city": city,
            "country": country,
            "opened_date": messy_date(date(2019, 1, 1)
                                      + timedelta(days=random.randint(0, 1800))),
        })
    return stores


def buying_propensity(customer_ids):
    """How often each customer orders, as a weight.

    Uniform picking would give all 300 customers the same seven orders. A
    lognormal weight gives the long tail real customer bases have, and a tenth
    of them stay at zero: signed up, never ordered.
    """
    weights = []
    for _ in customer_ids:
        weights.append(0.0 if random.random() < 0.10 else random.lognormvariate(0, 1.0))
    return weights


def make_orders(customer_ids, store_ids):
    weights = buying_propensity(customer_ids)
    orders = []
    for order_id in range(100000, 100000 + N_ORDERS):
        status = random.choice(STATUSES)
        payment = random.choice(PAYMENT_METHODS)
        orders.append({
            "order_id": order_id,
            "customer_id": random.choices(customer_ids, weights=weights)[0],
            "store_id": random.choice(store_ids),
            "order_date": messy_date(seasonal_day()),
            "status": status.upper() if random.random() < 0.09 else status,
            "payment_method": messy_case(payment),
        })

    duplicates = [dict(row) for row in random.sample(orders, 12)]
    defect("duplicate order row", len(duplicates))
    orders += duplicates

    # Orphans, quarantined later by int_order_items_enriched
    orders.append({
        "order_id": 900001, "customer_id": 7777, "store_id": random.choice(store_ids),
        "order_date": "2025-02-14", "status": "delivered", "payment_method": "card",
    })
    defect("order from an unknown customer")
    orders.append({
        "order_id": 900002, "customer_id": random.choice(customer_ids), "store_id": 99,
        "order_date": "2025-02-15", "status": "delivered", "payment_method": "card",
    })
    defect("order from an unknown store")
    orders.append({
        "order_id": 900003, "customer_id": random.choice(customer_ids),
        "store_id": random.choice(store_ids), "order_date": "unknown date",
        "status": "delivered", "payment_method": "card",
    })
    defect("order with an unreadable date")

    random.shuffle(orders)
    return orders


def make_order_items(orders, catalogue):
    product_ids = sorted(catalogue)
    rows = []
    for order in orders:
        if order["order_id"] >= 900000:          # the orphan orders, handled below
            continue
        month = order["order_date"][5:7] if order["order_date"][4:5] == "-" \
            else order["order_date"][3:5]
        max_lines = 5 if month in ("11", "12") else 3
        chosen = random.sample(product_ids, random.randint(1, max_lines))
        for line_number, product_id in enumerate(chosen, start=1):
            quantity = random.choices([1, 2, 3, 4, 5], weights=[52, 26, 12, 6, 4])[0]
            if random.random() < 0.015:
                quantity = random.choice([0, -1, -2])
                defect("impossible quantity")

            price = catalogue[product_id]
            if random.random() < 0.05:           # a promotion on that line
                price = round(price * random.uniform(0.80, 0.95), 2)

            discount = ""
            roll = random.random()
            if roll < 0.10:
                discount = f"{random.choice([5, 10, 15, 20])}%"
                defect("discount written as '10%'")
            elif roll < 0.18:
                discount = f"0,{random.choice(['05', '10', '15'])}"
                defect("discount with a comma decimal separator")
            elif roll < 0.30:
                discount = f"{random.choice([0.05, 0.10, 0.15, 0.20]):.2f}"

            missing_price = random.random() < 0.04
            if missing_price:
                defect("missing price, recoverable from the catalogue")

            rows.append({
                "order_id": order["order_id"],
                "line_number": line_number,
                "product_id": product_id,
                "quantity": quantity,
                "unit_price": "" if missing_price else messy_amount(price),
                "discount_pct": discount,
            })

    duplicates = [dict(row) for row in random.sample(rows, 25)]
    defect("duplicate order line", len(duplicates))
    rows += duplicates

    # Lines whose order or product does not exist
    for order_id in (900001, 900002, 900003):
        rows.append({
            "order_id": order_id, "line_number": 1,
            "product_id": random.choice(product_ids), "quantity": 1,
            "unit_price": "", "discount_pct": "",
        })
    rows.append({
        "order_id": 100007, "line_number": 9, "product_id": 8888,
        "quantity": 1, "unit_price": "29.90", "discount_pct": "",
    })
    defect("order line for an unknown product")

    random.shuffle(rows)
    return rows


def write_csv(path, rows):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)
    print(f"  {path.name:18} {len(rows):6,} rows")


def main():
    print("Generating raw CSV files (with deliberate defects)...")
    customers = make_customers()
    products = make_products()
    stores = make_stores()

    customer_ids = sorted({int(row["customer_id"]) for row in customers
                           if int(row["customer_id"]) < 9000})
    store_ids = [int(row["store_id"]) for row in stores]
    catalogue = {int(row["product_id"]): float(row["unit_price"]
                                               .replace(" EUR", "").replace(",", "."))
                 for row in products if not row["unit_price"].startswith("-")}

    orders = make_orders(customer_ids, store_ids)
    order_items = make_order_items(orders, catalogue)

    write_csv(RAW_DIR / "customers.csv", customers)
    write_csv(RAW_DIR / "products.csv", products)
    write_csv(RAW_DIR / "stores.csv", stores)
    write_csv(RAW_DIR / "orders.csv", orders)
    write_csv(RAW_DIR / "order_items.csv", order_items)

    print("\nDefects injected, all of them handled in models/staging:")
    for name, count in sorted(defects.items(), key=lambda item: -item[1]):
        print(f"  {count:5,}  {name}")


if __name__ == "__main__":
    main()
