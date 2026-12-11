# `tests/assert_dim_date_covers_every_order.sql`

> The calendar must be wider than the data. Orders running past date_end would  
> be dropped by the inner join in fact_sales, without any error.

- **Kind**: dbt model
- **Size**: 13 lines, 1 statement(s)

## Upstream dependencies

- model `int_order_items_enriched` (via `ref`)
