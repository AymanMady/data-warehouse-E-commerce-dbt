"""Paths and database settings, read from .env.

dbt reads the same variables through profiles.yml, so the loader and dbt
always point at the same database.
"""

import logging
import os
from pathlib import Path

from dotenv import load_dotenv

ROOT = Path(__file__).resolve().parents[1]
load_dotenv(ROOT / ".env")

RAW_DIR = ROOT / "data" / "raw"
SQL_DIR = ROOT / "sql"

SOURCES = {
    "customers": RAW_DIR / "customers.csv",
    "products": RAW_DIR / "products.csv",
    "stores": RAW_DIR / "stores.csv",
    "orders": RAW_DIR / "orders.csv",
    "order_items": RAW_DIR / "order_items.csv",
}

DB = {
    "host": os.getenv("POSTGRES_HOST", "localhost"),
    "port": os.getenv("POSTGRES_PORT", "5434"),
    "user": os.getenv("POSTGRES_USER", "dwh"),
    "password": os.getenv("POSTGRES_PASSWORD", "dwh"),
    "dbname": os.getenv("POSTGRES_DB", "ecommerce"),
}


def setup_logging(level=logging.INFO):
    logging.basicConfig(
        level=level,
        format="%(asctime)s | %(levelname)-7s | %(message)s",
        datefmt="%H:%M:%S",
    )
