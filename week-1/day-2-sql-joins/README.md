# Day 2 — SQL Joins — Combining Tables

**Database:** `../data/week1_analytics.db` (SQLite 3.50.4 — supports `RIGHT JOIN` and `FULL OUTER JOIN` natively)

## Files
- `queries_day2.sql` — 8 queries demonstrating:
  - `INNER JOIN` across `superstore_orders` + 4 dimension tables (`dim_products`, `dim_customers`, `dim_regions`, `dim_dates`)
  - `LEFT JOIN` (all regions including planned `Canada` with 0 orders)
  - `RIGHT JOIN` (all NSE 500 industries including watchlist `Renewable Energy`)
  - `FULL OUTER JOIN` (complete alignment audit between `dim_regions` and orders)
  - `SELF-JOIN` (comparing same-industry NSE 500 peer market caps)
  - Fan-out / duplicate-row diagnosis & cardinality validation (confirming 9,994 base rows == 9,994 joined rows!)
- `day2_query_outputs.txt` — Verified execution output of all 8 queries.
- `joined_sales_dimensions_export.csv` — Exported 500-row joined dimension table slice for dashboard use (`Q1`).

## Key Data Quality Catch
In canonical `Sample - Superstore.csv`, **32 `product_id` values** map to multiple `product_name` strings (or deduplicated count shown in `Q6`). Deduplicating `dim_products` on `product_id` prevents many-to-many JOIN fan-out and keeps total order lines strictly at **9,994**.
