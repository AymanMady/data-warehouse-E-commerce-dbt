# `scripts/preview_marts.py`

> Print a few rows from each mart, without a SQL client.

Reference for the public API of `scripts/preview_marts.py` (92 lines),
extracted from the source code: signatures and docstrings.

## Imports

- Project: `src.db`
- Standard library: `pathlib`, `sys`

## Constants

- `QUERIES` (dict with 4 keys)

## Functions

### `render`

```python
render(title, headers, rows)
```

### `format_cell`

```python
format_cell(value)
```

### `main`

```python
main() -> int
```

## Usage

This module is also a script:

```bash
python scripts/preview_marts.py
```
