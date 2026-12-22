"""Generates a synthetic two-year e-commerce dataset (customers, products, orders, order lines).

Patterns are built in for the analysis to find: seasonality (Q4 peak), growth,
channel differences, and repeat-purchase behaviour that falls over time.
"""
from __future__ import annotations

import csv
import math
import random
from datetime import date, timedelta
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "data"
CATEGORIES = {
    "Electronics": (80, 600), "Home & Kitchen": (15, 180), "Fashion": (10, 120),
    "Books": (5, 40), "Sports": (20, 250), "Beauty": (8, 70),
}
CHANNELS = [("Organic search", 0.35), ("Paid ads", 0.25), ("Email", 0.15),
            ("Social", 0.15), ("Referral", 0.10)]
REGIONS = [("North", 0.3), ("South", 0.3), ("West", 0.25), ("East", 0.15)]


def _pick(rng, weighted):
    r, acc = rng.random(), 0.0
    for value, w in weighted:
        acc += w
        if r <= acc:
            return value
    return weighted[-1][0]


def generate(seed: int = 42) -> None:
    rng = random.Random(seed)
    OUT.mkdir(parents=True, exist_ok=True)
    start, end = date(2025, 1, 1), date(2026, 12, 31)

    products = []
    pid = 1
    for cat, (lo, hi) in CATEGORIES.items():
        for _ in range(12):
            products.append([pid, f"{cat.split()[0]} item {pid:03d}", cat, round(rng.uniform(lo, hi), 2)])
            pid += 1

    customers, orders, lines = [], [], []
    oid = lid = 1
    day = start
    cid = 1
    while day <= end:
        months = (day.year - start.year) * 12 + day.month - 1
        season = 1 + 0.6 * max(0, math.cos((day.month - 11.5) / 12 * 2 * math.pi)) ** 3
        new_today = int(rng.gauss(6 + months * 0.25, 2) * season)
        for _ in range(max(0, new_today)):
            channel = _pick(rng, CHANNELS)
            customers.append([cid, day.isoformat(), channel, _pick(rng, REGIONS)])
            # Each customer places a first order on signup, then maybe repeat orders.
            repeat_prob = {"Email": 0.55, "Referral": 0.5, "Organic search": 0.4,
                           "Social": 0.3, "Paid ads": 0.25}[channel]
            order_day, n = day, 0
            while order_day <= end and (n == 0 or rng.random() < repeat_prob * (0.85 ** n)):
                status = "Returned" if rng.random() < 0.06 else "Completed"
                orders.append([oid, cid, order_day.isoformat(), channel, status])
                for _ in range(rng.choices([1, 2, 3, 4], [0.5, 0.3, 0.15, 0.05])[0]):
                    p = rng.choice(products)
                    discount = rng.choice([0, 0, 0, 0.1, 0.2]) if order_day.month in (11, 12) else rng.choice([0, 0, 0.05])
                    lines.append([lid, oid, p[0], rng.choices([1, 2, 3], [0.75, 0.2, 0.05])[0], p[3], discount])
                    lid += 1
                oid += 1
                n += 1
                order_day = order_day + timedelta(days=rng.randint(20, 120))
            cid += 1
        day += timedelta(days=1)

    for name, header, rows in (
        ("products", ["product_id", "product_name", "category", "list_price"], products),
        ("customers", ["customer_id", "signup_date", "acquisition_channel", "region"], customers),
        ("orders", ["order_id", "customer_id", "order_date", "channel", "status"], orders),
        ("order_lines", ["line_id", "order_id", "product_id", "quantity", "unit_price", "discount"], lines),
    ):
        with open(OUT / f"{name}.csv", "w", newline="") as f:
            w = csv.writer(f)
            w.writerow(header)
            w.writerows(rows)
    print(f"{len(customers)} customers, {len(orders)} orders, {len(lines)} order lines, {len(products)} products")


if __name__ == "__main__":
    generate()
