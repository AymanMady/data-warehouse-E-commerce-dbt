"""Load the raw CSV files into PostgreSQL - the E and the L of ELT.

Creates the landing tables and copies the files into them. It cleans nothing
and rejects nothing: every transformation lives in dbt. Re-running replaces
the landing data, so the pipeline is idempotent.

    python -m src.load_raw
"""

import logging
import sys

from src.config import SOURCES, SQL_DIR, setup_logging
from src.db import check_connection, connect, copy_csv, run_sql_file

logger = logging.getLogger(__name__)


def main() -> int:
    setup_logging()
    logger.info("Loading the raw layer")

    if not check_connection():
        logger.error("Start the database first: make up")
        return 1

    missing = [str(path) for path in SOURCES.values() if not path.exists()]
    if missing:
        logger.error("Missing CSV files, run `make data` first: %s", ", ".join(missing))
        return 1

    run_sql_file(SQL_DIR / "00_raw_schema.sql")

    total = 0
    with connect() as connection:
        for name, path in SOURCES.items():
            table = f"raw.{name}"
            rows = copy_csv(connection, path, table)
            total += rows
            with connection.cursor() as cursor:
                cursor.execute(
                    "INSERT INTO raw._load_audit (table_name, row_count, source_file)"
                    " VALUES (%s, %s, %s)",
                    (table, rows, path.name),
                )
            logger.info("  %-16s %6d rows", table, rows)

    logger.info("Raw layer loaded: %d rows. Next: dbt build", total)
    return 0


if __name__ == "__main__":
    sys.exit(main())
