-- The landing zone: an exact copy of the source files.
--
-- Every column is TEXT and there are no constraints, so the loader can never
-- reject a row. Typing and cleaning happen in dbt, one layer later.
--
-- Safe to re-run.

CREATE SCHEMA IF NOT EXISTS raw;

DROP TABLE IF EXISTS raw.customers;
CREATE TABLE raw.customers (
    customer_id TEXT,
    first_name  TEXT,
    last_name   TEXT,
    email       TEXT,
    city        TEXT,
    country     TEXT,
    signup_date TEXT,
    -- Read by `dbt source freshness`
    _loaded_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS raw.products;
CREATE TABLE raw.products (
    product_id   TEXT,
    product_name TEXT,
    category     TEXT,
    unit_price   TEXT,
    is_active    TEXT,
    -- Read by `dbt source freshness`
    _loaded_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS raw.stores;
CREATE TABLE raw.stores (
    store_id    TEXT,
    store_name  TEXT,
    channel     TEXT,
    city        TEXT,
    country     TEXT,
    opened_date TEXT,
    -- Read by `dbt source freshness`
    _loaded_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS raw.orders;
CREATE TABLE raw.orders (
    order_id       TEXT,
    customer_id    TEXT,
    store_id       TEXT,
    order_date     TEXT,
    status         TEXT,
    payment_method TEXT,
    -- Read by `dbt source freshness`
    _loaded_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS raw.order_items;
CREATE TABLE raw.order_items (
    order_id     TEXT,
    line_number  TEXT,
    product_id   TEXT,
    quantity     TEXT,
    unit_price   TEXT,
    discount_pct TEXT,
    -- Read by `dbt source freshness`
    _loaded_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Ingestion metadata: when the data landed, and how much of it.
CREATE TABLE IF NOT EXISTS raw._load_audit (
    table_name  TEXT        NOT NULL,
    row_count   BIGINT      NOT NULL,
    source_file TEXT        NOT NULL,
    loaded_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
