# Day 3 — SQL Aggregations (`GROUP BY` & `HAVING`)

**Database:** `../data/week1_analytics.db`

## Files
- `queries_day3.sql` — 9 queries covering `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `GROUP BY` (by region, category, month, industry), `HAVING` filtering (low-revenue / loss-making sub-categories and high-ROE NSE 500 sectors), top 10 products by quantity, MoM growth with `LAG()`, and a cumulative running total window function (`SUM() OVER()`).
- `day3_query_outputs.txt` — Verified execution output of all 9 queries.
- `regional_kpis_export.csv` — Exported regional KPI summary (`Q2`).

## Viva Notes
- **`WHERE` vs `HAVING`:** `WHERE` filters raw rows **before** grouping; `HAVING` filters grouped/aggregated rows **after** `GROUP BY`.
- **Aggregates in `WHERE`:** Not allowed (aggregates are computed after `WHERE`). Use `HAVING` or a CTE/subquery instead.
- **Window Functions vs `GROUP BY`:** `GROUP BY` collapses rows to one row per group; window functions (`OVER(...)`) compute running/ranking metrics while preserving every original row.
