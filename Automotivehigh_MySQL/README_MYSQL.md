# Automotivehigh Stage 2 — MySQL 8 Edition

This version is adapted for **MySQL 8.0+**. The earlier `automotivehigh.db` and unmodified SQL files are SQLite-specific; do not try to open the `.db` file as a MySQL database or run SQLite scripts directly in MySQL Workbench.

## Project data notice

No actual Automotivehigh event export was supplied. The included CSV files are **synthetic demonstration data** (10,000 enquiries). The assumed completed conversion event is a **customer-approved, paid service/repair order**. Confirm this definition and obtain approval before treating the sample results as company findings.

## Requirements

- MySQL Server 8.0 or newer
- MySQL Workbench (recommended GUI)
- Python 3.10+ only for the CSV loading helper

## Step-by-step on Windows

1. Extract this folder.
2. Open MySQL Workbench and connect to your local MySQL Server (usually `localhost`, port `3306`).
3. Open `sql/00_create_schema_mysql.sql` and click the lightning-bolt Execute button. This creates the `automotivehigh` database, five tables, indexes, and the `v_enquiry_funnel` view.
4. Open PowerShell in this project folder and install the connector: `py -m pip install mysql-connector-python`.
5. Load the CSV files in the correct foreign-key order: `py src\load_mysql_data.py --user root`. Enter your MySQL password when prompted. Do not include the password in the command or save it in the script.
6. Return to MySQL Workbench, refresh the Schemas pane, select `automotivehigh`, and execute SQL files `01_funnel_analysis_mysql.sql` to `05_data_quality_checks_mysql.sql` one by one.
7. Review the result grids and compare them with the query-results PDF in `outputs/`.

If the loader says tables already contain rows, it will stop rather than duplicate data. Only use `--reset` when you intentionally want to clear and reload these five project tables: `py src\load_mysql_data.py --user root --reset`.

## SQL file order

- `00_create_schema_mysql.sql` — create database, tables, keys, indexes, and analytical view.
- `01_funnel_analysis_mysql.sql` — sequential funnel counts, drop-offs, and stage conversion by region and customer type.
- `02_segment_comparison_mysql.sql` — key metrics and `RANK()` by region and customer type separately.
- `03_cross_segment_mysql.sql` — region × customer type comparison.
- `04_monthly_cohort_trend_mysql.sql` — monthly cohort conversion and `LAG()` comparison.
- `05_data_quality_checks_mysql.sql` — data integrity checks.

## Business definitions

The sequential funnel is Enquiry → Appointment booked → Vehicle checked in → Inspection completed → Quotation shared → Paid purchase. The view keeps the first event for each enquiry/stage using `ROW_NUMBER()` and checks timestamp order. The final purchase flag requires both a purchase event after the quotation and a linked service order with `payment_status = 'paid'`.

The segment constraint is applied to the funnel query by `region, customer_type`; the segment comparison reports all major metrics by region and by customer type separately, and the cross-segment query reports their intersection.

## Troubleshooting

- `Access denied`: confirm the MySQL username/password and server connection in Workbench.
- `Can't connect to MySQL server`: confirm MySQL Server is installed and running, not just Workbench.
- `Unknown database`: run `00_create_schema_mysql.sql` first.
- `No module named mysql`: run `py -m pip install mysql-connector-python` using the same Python launcher as your terminal.
- `Tables already contain rows`: do not rerun the loader unless you intend to reload; use `--reset` only when safe.

## Main deliverables

SQL scripts, schema diagram (`docs/schema_diagram.png`), and query-results PDF (`outputs/Automotivehigh_SQL_Query_Results.pdf`). The CSVs in `data/` supply the synthetic sample tables. The supplied SQLite database is intentionally not used by this MySQL edition.
