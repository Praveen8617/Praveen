-- ============================================================================
-- Week 1 — Day 4: SQL Subqueries & CTEs
-- Practice Project: ML Pipeline with MLflow
-- Datasets: Superstore Sales (9,994 rows) + NSE 500 (500 rows)
-- Database: week-1/data/week1_analytics.db (SQLite 3.50.4)
-- ============================================================================

-- Q1: Non-correlated subquery — Superstore orders above average order-line revenue
SELECT order_id, order_date, region, category, sub_category, sales, profit
FROM superstore_orders
WHERE sales > (SELECT AVG(sales) FROM superstore_orders)
ORDER BY sales DESC
LIMIT 15;

-- Q2: Non-correlated subquery — NSE 500 companies beating overall mean ROE with below-mean PE
SELECT symbol, company_name, industry, market_cap_cr, pe_ratio, roe_pct
FROM nse500_companies
WHERE roe_pct > (SELECT AVG(roe_pct) FROM nse500_companies)
  AND pe_ratio < (SELECT AVG(pe_ratio) FROM nse500_companies)
ORDER BY roe_pct DESC
LIMIT 15;

-- Q3: Correlated subquery — Top revenue order line inside each region
SELECT o.region, o.order_id, o.order_date, o.category, o.product_name, o.sales, o.profit
FROM superstore_orders o
WHERE o.sales = (
    SELECT MAX(o2.sales)
    FROM superstore_orders o2
    WHERE o2.region = o.region
)
ORDER BY o.sales DESC;

-- Q4: Correlated subquery — Top ROE company in each NSE 500 industry
SELECT n.industry, n.symbol, n.company_name, n.roe_pct, n.pe_ratio, n.market_cap_cr
FROM nse500_companies n
WHERE n.roe_pct = (
    SELECT MAX(n2.roe_pct)
    FROM nse500_companies n2
    WHERE n2.industry = n.industry
)
ORDER BY n.roe_pct DESC;

-- Q5: CTE — Monthly revenue and running total by month
WITH monthly_revenue AS (
    SELECT d.year,
           d.year_month,
           ROUND(SUM(o.sales), 2) AS revenue,
           ROUND(SUM(o.profit), 2) AS profit
    FROM superstore_orders o
    INNER JOIN dim_dates d ON o.order_date = d.date_key
    GROUP BY d.year, d.year_month
)
SELECT year,
       year_month,
       revenue,
       profit,
       ROUND(SUM(revenue) OVER (PARTITION BY year ORDER BY year_month), 2) AS ytd_revenue,
       ROUND(SUM(revenue) OVER (ORDER BY year_month), 2) AS cumulative_all_time_revenue
FROM monthly_revenue
ORDER BY year_month;

-- Q6: Chained CTEs (2 CTEs) — Year-over-Year (YoY) revenue comparison
WITH yearly_sales AS (
    SELECT d.year,
           COUNT(DISTINCT o.order_id) AS orders,
           ROUND(SUM(o.sales), 2) AS total_revenue,
           ROUND(SUM(o.profit), 2) AS total_profit
    FROM superstore_orders o
    INNER JOIN dim_dates d ON o.order_date = d.date_key
    GROUP BY d.year
),
yoy_calc AS (
    SELECT year,
           orders,
           total_revenue,
           total_profit,
           LAG(total_revenue) OVER (ORDER BY year) AS prev_year_revenue
    FROM yearly_sales
)
SELECT year,
       orders,
       total_revenue,
       total_profit,
       prev_year_revenue,
       ROUND((total_revenue - prev_year_revenue) * 100.0 / NULLIF(prev_year_revenue, 0), 2) AS yoy_growth_pct
FROM yoy_calc
ORDER BY year;

-- Q7: Chained CTEs + Window Function RANK() — Top 3 products per region by revenue
-- Exported to: top_products_cte_export.csv
WITH product_region_sales AS (
    SELECT o.region,
           p.product_id,
           p.product_name,
           p.category,
           SUM(o.quantity) AS units_sold,
           ROUND(SUM(o.sales), 2) AS total_revenue,
           ROUND(SUM(o.profit), 2) AS total_profit
    FROM superstore_orders o
    INNER JOIN dim_products p ON o.product_id = p.product_id
    GROUP BY o.region, p.product_id, p.product_name, p.category
),
ranked_products AS (
    SELECT *,
           RANK() OVER (PARTITION BY region ORDER BY total_revenue DESC) AS region_rank
    FROM product_region_sales
)
SELECT region, region_rank, product_id, product_name, category, units_sold, total_revenue, total_profit
FROM ranked_products
WHERE region_rank <= 3
ORDER BY region, region_rank;

-- Q8: Rewritten nested subquery as readable CTE — High-performing NSE 500 industries
WITH industry_benchmarks AS (
    SELECT industry,
           COUNT(*) AS n_companies,
           ROUND(AVG(roe_pct), 2) AS avg_roe,
           ROUND(AVG(pe_ratio), 2) AS avg_pe,
           ROUND(SUM(market_cap_cr), 2) AS total_mcap_cr
    FROM nse500_companies
    GROUP BY industry
),
market_avg AS (
    SELECT AVG(roe_pct) AS global_avg_roe,
           AVG(pe_ratio) AS global_avg_pe
    FROM nse500_companies
)
SELECT b.industry,
       b.n_companies,
       b.avg_roe,
       b.avg_pe,
       b.total_mcap_cr,
       ROUND(b.avg_roe - m.global_avg_roe, 2) AS roe_spread_vs_market,
       ROUND(b.avg_pe - m.global_avg_pe, 2) AS pe_spread_vs_market
FROM industry_benchmarks b
CROSS JOIN market_avg m
WHERE b.avg_roe >= m.global_avg_roe
ORDER BY b.avg_roe DESC;
