"""Database helpers, psycopg2 only.

This layer copies bytes from a CSV file into a TEXT table; interpreting them
is dbt's job. COPY does it in one round trip instead of thousands of INSERTs.
"""

import logging
from contextlib import contextmanager
from pathlib import Path

import psycopg2

from src.config import DB

logger = logging.getLogger(__name__)


@contextmanager
def connect():
    """Open a connection, commit on success, roll back on error."""
    connection = psycopg2.connect(**DB)
    try:
        yield connection
        connection.commit()
    except Exception:
        connection.rollback()
        raise
    finally:
        connection.close()


def check_connection() -> bool:
    """Return False instead of crashing when PostgreSQL is unreachable."""
    try:
        with connect() as connection, connection.cursor() as cursor:
            cursor.execute("SELECT 1")
        return True
    except Exception as error:
        logger.error("Cannot reach PostgreSQL at %s:%s - %s",
                     DB["host"], DB["port"], error)
        return False


def run_sql_file(path: Path) -> None:
    """Run a whole .sql file in one transaction."""
    with connect() as connection, connection.cursor() as cursor:
        cursor.execute(path.read_text(encoding="utf-8"))
    logger.info("Ran %s", path.name)


def copy_csv(connection, csv_path: Path, table: str) -> int:
    """Stream a CSV file into a raw table and return the row count."""
    # The column list comes from the file header, so PostgreSQL fills the
    # columns the file does not carry (_loaded_at) with their default.
    with csv_path.open("r", encoding="utf-8") as handle:
        columns = handle.readline().strip().split(",")
        with connection.cursor() as cursor:
            cursor.execute(f"TRUNCATE {table}")
            cursor.copy_expert(
                f"COPY {table} ({', '.join(columns)}) FROM STDIN WITH (FORMAT csv)",
                handle,   # already positioned after the header
            )
            cursor.execute(f"SELECT count(*) FROM {table}")
            return cursor.fetchone()[0]
