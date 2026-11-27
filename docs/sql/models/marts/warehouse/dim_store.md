# `models/marts/warehouse/dim_store.sql`

> One row per store. An online storefront is a store like any other here, so  
> "online versus retail" stays a simple group by.

- **Kind**: dbt model
- **Size**: 29 lines, 1 statement(s)

## Upstream dependencies

- model `country_regions` (via `ref`)
- model `stg_stores` (via `ref`)

## Steps (CTEs, in order)

1. `stores`
2. `regions`
