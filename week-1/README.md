# Week 1 — Data Foundations, SQL & Pandas Baseline

**Intern:** Praveen D (Data Analyst Intern — Cynaris Solutions, 21 Dec 2026 – 21 Mar 2027)  
**Repository:** `https://github.com/Praveen8617/Praveen` (branch `feature/week-1`)  
**Satisfies BOTH:**
- **My Learning — Week 1** (Days 1–5 Practical Tasks, Git Tasks, and CIA Insights)
- **Practice Project — ML Pipeline with MLflow** (Week 1 foundation using NSE 500 + Superstore)
- **Client Project — UrbanMobility Transit Analytics** (Week 1 Milestone: Stakeholder Brief + Data Inventory)

---

## Folder Structure

```text
week-1/
├── data/
│   ├── practice_nse500_companies_synthetic.csv   # 500 Indian companies (Cynaris portal dataset)
│   ├── Sample - Superstore.csv                   # 9,994 retail order lines (2014–2017)
│   └── week1_analytics.db                        # SQLite 3.50.4 star-schema database (7 tables)
├── day-1-sql-fundamentals/                       # Branch: feature/week-1-day-1
│   ├── load_db.py                                # Loads CSVs + builds normalized dims + verifies counts
│   ├── queries_day1.sql                          # 12 SELECT/WHERE/AND/OR/NOT/LIKE/IN/BETWEEN/IS NULL queries
│   ├── day1_query_outputs.txt
│   ├── high_value_orders_export.csv              # 220 profitable Tech orders >= $500 (West/East)
│   └── db_loaded_verification.png                # Visual proof of loaded tables & row counts
├── day-2-sql-joins/                              # Branch: feature/week-1-day-2
│   ├── queries_day2.sql                          # INNER, LEFT, RIGHT, FULL OUTER, SELF-JOIN + fan-out check
│   ├── day2_query_outputs.txt
│   └── joined_sales_dimensions_export.csv        # 500-row joined sales dimension slice
├── day-3-sql-aggregations/                       # Branch: feature/week-1-day-3
│   ├── queries_day3.sql                          # 9 KPI queries (GROUP BY, HAVING, Top 10, MoM, SUM OVER)
│   ├── day3_query_outputs.txt
│   └── regional_kpis_export.csv
├── day-4-sql-ctes/                               # Branch: feature/week-1-day-4
│   ├── queries_day4.sql                          # Non-correlated/correlated subqueries, CTEs, YoY, RANK()
│   ├── day4_query_outputs.txt
│   └── top_products_cte_export.csv
├── day-5-python-pandas/                          # Branch: feature/week-1-day-5
│   ├── analysis_day5.ipynb                       # Executed Pandas EDA notebook on BOTH datasets
│   ├── superstore_revenue_histograms.png         # 4-panel distribution & trend chart
│   ├── superstore_cleaned.csv
│   ├── nse500_cleaned.csv
│   └── regional_category_summary.csv
└── client-project-urbanmobility/                 # Client Project Week 1 Milestone
    ├── audit_data_pack.py                        # Audits all 8 UrbanMobility files
    ├── data_inventory_report.csv
    ├── urbanmobility_data_quality_summary.png
    ├── UrbanMobility_Week1_Stakeholder_Brief_and_Data_Inventory.md
    └── UrbanMobility_Week1_Stakeholder_Brief_and_Data_Inventory.pdf
```

---

## Verified Week 1 KPI Highlights

| Dataset | Rows | Nulls / Dupes | Key Metrics |
|---|---:|---|---|
| **Superstore Sales** (`2014–2017`) | 9,994 | 0 / 0 | Revenue **$2,297,200.86** · Profit **$286,397.02** (**12.47%** margin) · 5,009 orders · 793 customers |
| **NSE 500 (Synthetic)** | 500 | 0 / 0 | 10 industries · Median market cap **₹7,989 Cr** · Max **₹619,043 Cr** · Avg P/E **24.73** · Avg ROE **15.19%** |

- **Regional Performance (Superstore):** West `$725,457.82` (14.94% margin) · East `$678,781.24` (13.48%) · Central `$501,239.89` (7.92%, highest avg discount 24.04%) · South `$391,721.91` (11.93%).
- **SQL Join Integrity Catch:** 32 `product_id`s map to multiple `product_name` strings in raw Superstore; deduplicating `dim_products` preserves **exact 1:1 cardinality (`9,994 == 9,994`)**.

---

## CIA AI Mentor Takeaways Logged (`/candidate/cia`)
All 5 daily prompts + 2 career/skills searches were logged in the portal (`log_id` 1141–1147):
- **Day 1 (`log_id 1141`):** Avoid `SELECT *` in production, `= NULL`, missing `JOIN ON` predicates, and non-sargable `WHERE YEAR(col)` filters; prioritize core SQL + window functions + CTEs + Git/BI.
- **Day 2 (`log_id 1142`):** Use `INNER JOIN` for matching active records, `LEFT JOIN` for retaining unmatched rows/dormant accounts (put right-table filters inside `ON`), filter early, and index join keys.
- **Day 3 (`log_id 1143`):** Core retail KPIs with `GROUP BY` include Total Revenue, AOV, Gross Margin (`NULLIF` guard), YoY growth, and Customer Retention Rate; use `SUM(CASE WHEN ...)` for P&L-style reporting.
- **Day 4 (`log_id 1144`):** CTEs improve readability, reuse, and debugging (with engine-specific materialization notes for Redshift vs Postgres 15+); recursive CTEs power hierarchies, BOM, date spines, and data lineage.
- **Day 5 (`log_id 1145`):** Combine `info()/describe()/isnull().sum()/value_counts()/groupby()` with Matplotlib/Seaborn/Plotly, SciPy/statsmodels, scikit-learn/XGBoost, Great Expectations, SQLAlchemy, and MLflow.

---

## How to Reproduce Locally
```bash
cd week-1/day-1-sql-fundamentals
python load_db.py                                 # builds week-1/data/week1_analytics.db
# Open week-1/day-5-python-pandas/analysis_day5.ipynb in Jupyter / VS Code
```
