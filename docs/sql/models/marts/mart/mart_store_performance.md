# `models/marts/mart/mart_store_performance.sql`

> One row per store. Revenue alone flatters old stores and big cities, so  
> revenue per active month and average order value sit next to it.

- **Kind**: dbt model
- **Size**: 62 lines, 1 statement(s)

## Upstream dependencies

- model `dim_date` (via `ref`)
- model `dim_store` (via `ref`)
- model `fact_sales` (via `ref`)

## Steps (CTEs, in order)

1. `sales`
2. `per_store`
