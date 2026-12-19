# Configuration

Environment variables read by the project. Copy `.env.example` to `.env`
and adjust the values; `.env` is git-ignored and must never be committed.

| Variable | Example value | Notes |
|---|---|---|
| `POSTGRES_USER` | `dwh` | Copy to .env (never committed) and adjust if a port is already taken. |
| `POSTGRES_PASSWORD` | *(secret — choose your own)* | — |
| `POSTGRES_DB` | `ecommerce` | — |
| `POSTGRES_HOST` | `localhost` | — |
| `POSTGRES_PORT` | `5434` | — |
| `ADMINER_PORT` | `8082` | — |
| `DBT_TARGET_SCHEMA` | `dbt` | Fallback schema, used only by resources that do not set one of their own. Each layer names its schema explicitly (staging, intermediate,… |
