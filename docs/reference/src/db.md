# `src/db.py`

> Database helpers, psycopg2 only.

Reference for the public API of `src/db.py` (64 lines),
extracted from the source code: signatures and docstrings.

## Imports

- Third-party: `psycopg2`
- Project: `src.config`
- Standard library: `contextlib`, `logging`, `pathlib`

## Functions

### `connect`

```python
connect()
```

Open a connection, commit on success, roll back on error.

### `check_connection`

```python
check_connection() -> bool
```

Return False instead of crashing when PostgreSQL is unreachable.

### `run_sql_file`

```python
run_sql_file(path: Path) -> None
```

Run a whole .sql file in one transaction.

### `copy_csv`

```python
copy_csv(connection, csv_path: Path, table: str) -> int
```

Stream a CSV file into a raw table and return the row count.
