# Day 1 — SQL Fundamentals (`SELECT`, `FROM`, `WHERE`)

**Datasets:** `practice_nse500_companies_synthetic.csv` (500 rows) + `Sample - Superstore.csv` (9,994 rows)  
**Database:** `../data/week1_analytics.db` (SQLite 3.50.4)

## Files
- `load_db.py` — Loads both Practice Project CSVs into SQLite, creates normalized dimension tables (`dim_products`, `dim_customers`, `dim_regions`, `dim_dates`, `dim_industries`), verifies row counts match source files, and generates `db_loaded_verification.png`.
- `queries_day1.sql` — 12 SQL queries covering `SELECT`, `FROM`, `WHERE`, `AND`, `OR`, `NOT`, `LIKE`, `IN`, `BETWEEN`, `IS NULL`, row count checks, and derived calculations.
- `day1_query_outputs.txt` — Verified execution output of all 12 queries.
- `high_value_orders_export.csv` — CSV export of profitable Technology orders ≥ $500 in West/East (`Q8`).
- `db_loaded_verification.png` — Visual proof of both datasets loaded into SQLite with matching row counts.

## How to Run
```bash
python load_db.py
```

## Viva Notes
- **Clause Execution Order:** `FROM` → `JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `DISTINCT` → `ORDER BY` → `LIMIT`.
- **`=` vs `LIKE`:** `=` checks exact equality; `LIKE` performs pattern matching with `%` (zero or more chars) and `_` (single char).
- **`IS NULL` vs `= NULL`:** `NULL` represents an unknown value; `= NULL` evaluates to `UNKNOWN` (never true), whereas `IS NULL` explicitly tests for missingness.
