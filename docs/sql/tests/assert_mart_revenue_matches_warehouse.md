# `tests/assert_mart_revenue_matches_warehouse.sql`

> The mart must agree with the star schema it was built from.  
> A singular test is a SELECT that must return no rows.

- **Kind**: dbt model
- **Size**: 26 lines, 1 statement(s)

## Upstream dependencies

- model `fact_sales` (via `ref`)
- model `mart_monthly_revenue` (via `ref`)

## Steps (CTEs, in order)

1. `warehouse_total`
2. `mart_total`
