"""Load the Automotivehigh CSV sample data into a MySQL 8 database.

Prerequisite: run sql/00_create_schema_mysql.sql in MySQL Workbench first.
Install connector: py -m pip install mysql-connector-python
Run: py src\\load_mysql_data.py --user root
Add --reset only when you intentionally want to replace existing project rows.
"""
from __future__ import annotations
import argparse
import csv
from getpass import getpass
from pathlib import Path
import sys

try:
    import mysql.connector
except ImportError:
    raise SystemExit("Missing connector. Install with: py -m pip install mysql-connector-python")

ROOT = Path(__file__).resolve().parents[1]
TABLES = ["customers", "vehicles", "enquiries", "funnel_events", "service_orders"]
BATCH_SIZE = 1000


def main() -> int:
    parser = argparse.ArgumentParser(description="Load Automotivehigh CSV tables into MySQL")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=3306)
    parser.add_argument("--user", default="root")
    parser.add_argument("--database", default="automotivehigh")
    parser.add_argument("--reset", action="store_true", help="Delete current rows in these project tables before loading")
    args = parser.parse_args()

    password = getpass(f"MySQL password for {args.user}@{args.host}: ")
    conn = mysql.connector.connect(
        host=args.host, port=args.port, user=args.user, password=password,
        database=args.database, autocommit=False
    )
    try:
        cur = conn.cursor()
        existing = {}
        for table in TABLES:
            cur.execute(f"SELECT COUNT(*) FROM `{table}`")
            existing[table] = cur.fetchone()[0]
        if any(existing.values()) and not args.reset:
            raise SystemExit(
                "Tables already contain rows. Nothing was changed. "
                "Use --reset only if you want to replace the existing project data. "
                f"Existing row counts: {existing}"
            )
        if args.reset:
            cur.execute("SET FOREIGN_KEY_CHECKS = 0")
            for table in reversed(TABLES):
                cur.execute(f"TRUNCATE TABLE `{table}`")
            cur.execute("SET FOREIGN_KEY_CHECKS = 1")

        for table in TABLES:
            csv_path = ROOT / "data" / f"{table}.csv"
            if not csv_path.exists():
                raise FileNotFoundError(f"Required CSV missing: {csv_path}")
            with csv_path.open("r", encoding="utf-8-sig", newline="") as f:
                reader = csv.DictReader(f)
                columns = reader.fieldnames
                if not columns:
                    raise ValueError(f"No header row found in {csv_path}")
                col_sql = ", ".join(f"`{c}`" for c in columns)
                placeholders = ", ".join(["%s"] * len(columns))
                sql = f"INSERT INTO `{table}` ({col_sql}) VALUES ({placeholders})"
                batch = []
                inserted = 0
                for row in reader:
                    batch.append(tuple(value if value != "" else None for value in row.values()))
                    if len(batch) >= BATCH_SIZE:
                        cur.executemany(sql, batch)
                        inserted += len(batch)
                        batch.clear()
                if batch:
                    cur.executemany(sql, batch)
                    inserted += len(batch)
            print(f"{table}: loaded {inserted:,} rows")
        conn.commit()
        print(f"\nData load completed in database `{args.database}`.")
        print("Next: run SQL files 01 through 05 in MySQL Workbench.")
        return 0
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


if __name__ == "__main__":
    sys.exit(main())
