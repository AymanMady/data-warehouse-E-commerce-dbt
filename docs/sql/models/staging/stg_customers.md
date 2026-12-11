# `models/staging/stg_customers.sql`

> One clean row per customer.  
> Rows without an email are dropped: email is the business key.  
> When the same customer_id appears twice, the most recent row wins.

- **Kind**: dbt model
- **Size**: 55 lines, 1 statement(s)

## Upstream dependencies

- source `raw.customers`

## Steps (CTEs, in order)

1. `source`
2. `cleaned`
3. `deduplicated`
