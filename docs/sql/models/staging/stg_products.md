# `models/staging/stg_products.sql`

> One clean row per product.  
> Products without a readable, positive price are dropped: they would become  
> free revenue downstream.

- **Kind**: dbt model
- **Size**: 47 lines, 1 statement(s)

## Upstream dependencies

- source `raw.products`

## Steps (CTEs, in order)

1. `source`
2. `cleaned`
3. `deduplicated`
