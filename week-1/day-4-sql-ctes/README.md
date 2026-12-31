# Day 4 — SQL Subqueries & CTEs

**Database:** `../data/week1_analytics.db`

## Files
- `queries_day4.sql` — 8 queries covering:
  - Non-correlated subqueries (`Q1` above-average Superstore orders, `Q2` high-ROE/low-PE NSE 500 stocks)
  - Correlated subqueries (`Q3` top order per region, `Q4` top ROE company per industry)
  - Single & chained CTEs (`Q5` monthly & YTD running totals, `Q6` YoY revenue comparison)
  - Chained CTEs + `RANK() OVER()` (`Q7` top 3 products per region)
  - Readable CTE refactor vs nested subqueries (`Q8` NSE 500 industry vs market spread)
- `day4_query_outputs.txt` — Verified execution output of all 8 queries.
- `top_products_cte_export.csv` — Exported top 3 products per region (`Q7`).

## Viva Notes
- **Correlated vs Non-correlated:** A non-correlated subquery runs once independently; a correlated subquery references the outer query row and conceptually evaluates per row.
- **`WITH` clause:** Defines named temporary result sets (CTEs) that make multi-step SQL pipelines readable, debuggable, and reusable.
- **`EXISTS` vs `IN`:** `EXISTS` short-circuits on the first match and handles `NULL`s safely; `NOT IN` can return empty sets if the subquery contains any `NULL`.
