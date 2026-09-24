"""Print a few rows from each mart, without a SQL client.

    python scripts/preview_marts.py     (or: make preview)

Read-only. Every figure is computed in SQL inside dbt; Python only lines up
the columns.
"""

import sys
from pathlib import Path

# Run as `python scripts/preview_marts.py` from anywhere: make the project root
# importable so `src` is found without installing the project as a package.
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from src.db import connect  # noqa: E402

QUERIES = {
    "Revenue by month (last 6)": """
        select year_month, orders, customers, revenue,
               average_order_value, revenue_growth_pct
        from mart.mart_monthly_revenue
        order by month_start_date desc
        limit 6
    """,
    "Top products": """
        select revenue_rank, product_name, category, abc_class, units_sold,
               revenue, revenue_share_pct
        from mart.mart_product_performance
        order by revenue_rank
        limit 8
    """,
    "Stores": """
        select revenue_rank, store_name, channel, orders, revenue,
               average_order_value, cancellation_rate_pct
        from mart.mart_store_performance
        order by revenue_rank
        limit 8
    """,
    "Customers by RFM segment": """
        select rfm_label,
               count(*)                        as customers,
               round(avg(recency_days))        as avg_days_since_order,
               round(avg(frequency), 1)        as avg_orders,
               round(avg(monetary))            as avg_lifetime_revenue,
               round(sum(monetary))            as total_revenue
        from mart.mart_customer_rfm
        group by rfm_label
        order by total_revenue desc
    """,
}


def render(title, headers, rows):
    print(f"\n{title}")
    widths = [
        max(len(str(header)), *(len(format_cell(row[i])) for row in rows))
        for i, header in enumerate(headers)
    ]
    print("  " + "  ".join(h.ljust(w) for h, w in zip(headers, widths, strict=True)))
    print("  " + "  ".join("-" * w for w in widths))
    for row in rows:
        print("  " + "  ".join(format_cell(value).ljust(width)
                               for value, width in zip(row, widths, strict=True)))


def format_cell(value):
    if value is None:
        return "-"
    if isinstance(value, float) or type(value).__name__ == "Decimal":
        return f"{value:,.2f}"
    return str(value)


def main() -> int:
    try:
        with connect() as connection:
            for title, sql in QUERIES.items():
                with connection.cursor() as cursor:
                    cursor.execute(sql)
                    headers = [column.name for column in cursor.description]
                    rows = cursor.fetchall()
                render(title, headers, rows)
    except Exception as error:
        print(f"Cannot read the marts: {error}\nRun `make up && make all` first.")
        return 1
    print()
    return 0


if __name__ == "__main__":
    sys.exit(main())
