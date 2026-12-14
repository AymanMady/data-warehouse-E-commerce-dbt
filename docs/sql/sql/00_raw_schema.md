# `sql/00_raw_schema.sql`

> The landing zone: an exact copy of the source files.  
> Every column is TEXT and there are no constraints, so the loader can never  
> reject a row. Typing and cleaning happen in dbt, one layer later.  
> Safe to re-run.

- **Kind**: DDL script
- **Size**: 76 lines, 12 statement(s)

## Objects created

| Type | Name |
|---|---|
| schema | `raw` |
| table | `raw.customers` |
| table | `raw.products` |
| table | `raw.stores` |
| table | `raw.orders` |
| table | `raw.order_items` |
| table | `raw._load_audit` |
