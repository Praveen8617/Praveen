-- ============================================================================
-- Week 1 — Day 2: SQL Joins — Combining Tables
-- Practice Project: ML Pipeline with MLflow
-- Datasets: Superstore Star Schema + NSE 500 Industry Dimension
-- Database: week-1/data/week1_analytics.db (SQLite 3.50.4 — native RIGHT/FULL OUTER JOIN)
-- ============================================================================

-- Q1: INNER JOIN — Combine sales fact table with product, customer, and date dimensions
-- Exported to: joined_sales_dimensions_export.csv (first 500 rows for dashboard use)
SELECT o.row_id,
       o.order_id,
       d.date_key AS order_date,
       d.year,
       d.quarter,
       d.year_month,
       c.customer_name,
       c.segment,
       r.region,
       r.region_manager,
       p.category,
       p.sub_category,
       p.product_name,
       o.sales,
       o.quantity,
       o.discount,
       o.profit
FROM superstore_orders o
INNER JOIN dim_products  p ON o.product_id  = p.product_id
INNER JOIN dim_customers c ON o.customer_id = c.customer_id
INNER JOIN dim_regions   r ON o.region      = r.region
INNER JOIN dim_dates     d ON o.order_date  = d.date_key
ORDER BY d.date_key DESC, o.sales DESC
LIMIT 500;

-- Q2: LEFT JOIN — Show ALL regions (including planned 'Canada' with 0 orders)
SELECT r.region,
       r.region_manager,
       r.market_status,
       COUNT(o.row_id) AS order_lines,
       ROUND(COALESCE(SUM(o.sales), 0), 2) AS total_sales,
       ROUND(COALESCE(SUM(o.profit), 0), 2) AS total_profit
FROM dim_regions r
LEFT JOIN superstore_orders o ON r.region = o.region
GROUP BY r.region, r.region_manager, r.market_status
ORDER BY total_sales DESC;

-- Q3: RIGHT JOIN — Preserve every industry in dim_industries (shows 'Renewable Energy' watchlist)
SELECT i.industry,
       i.sector_group,
       i.benchmark_pe,
       i.coverage_status,
       COUNT(n.symbol) AS company_count,
       ROUND(AVG(n.pe_ratio), 2) AS avg_pe_ratio
FROM nse500_companies n
RIGHT JOIN dim_industries i ON n.industry = i.industry
GROUP BY i.industry, i.sector_group, i.benchmark_pe, i.coverage_status
ORDER BY company_count DESC;

-- Q4: FULL OUTER JOIN — Audit complete alignment between active orders and region master
SELECT COALESCE(r.region, o.region) AS region,
       r.market_status,
       COUNT(o.row_id) AS order_lines,
       ROUND(COALESCE(SUM(o.sales), 0), 2) AS total_sales
FROM dim_regions r
FULL OUTER JOIN superstore_orders o ON r.region = o.region
GROUP BY COALESCE(r.region, o.region), r.market_status
ORDER BY order_lines DESC;

-- Q5: SELF-JOIN — Compare pairs of same-industry NSE 500 stocks where A has >2x market cap of B
SELECT a.industry,
       a.symbol AS larger_symbol,
       a.market_cap_cr AS larger_mcap_cr,
       b.symbol AS peer_symbol,
       b.market_cap_cr AS peer_mcap_cr,
       ROUND(a.market_cap_cr * 1.0 / b.market_cap_cr, 2) AS mcap_ratio
FROM nse500_companies a
INNER JOIN nse500_companies b
    ON a.industry = b.industry
   AND a.symbol <> b.symbol
   AND a.market_cap_cr >= 2.0 * b.market_cap_cr
WHERE a.industry = 'IT'
  AND b.market_cap_cr >= 5000
ORDER BY mcap_ratio DESC
LIMIT 15;

-- Q6: Fan-out / duplicate-row diagnosis — Check why joining raw product_name mappings duplicates rows
-- Shows product_ids in Superstore that have >1 distinct product_name in the source CSV.
SELECT product_id,
       COUNT(DISTINCT product_name) AS distinct_names,
       GROUP_CONCAT(DISTINCT product_name) AS names
FROM superstore_orders
GROUP BY product_id
HAVING COUNT(DISTINCT product_name) > 1
LIMIT 10;

-- Q7: Cardinality / fan-out validation — Verify deduplicated dim_products produces 1:1 row count
SELECT 'base_superstore_orders' AS check_name, COUNT(*) AS row_count
FROM superstore_orders
UNION ALL
SELECT 'inner_join_dedup_dims' AS check_name, COUNT(*) AS row_count
FROM superstore_orders o
INNER JOIN dim_products  p ON o.product_id  = p.product_id
INNER JOIN dim_customers c ON o.customer_id = c.customer_id
INNER JOIN dim_regions   r ON o.region      = r.region
INNER JOIN dim_dates     d ON o.order_date  = d.date_key;
-- Both counts MUST equal 9,994 (proving zero fan-out and zero lost rows).

-- Q8: Multi-table business insight — NSE 500 valuation vs sector benchmark PE
SELECT i.sector_group,
       i.industry,
       i.benchmark_pe,
       COUNT(n.symbol) AS companies,
       ROUND(AVG(n.pe_ratio), 2) AS actual_avg_pe,
       ROUND(AVG(n.pe_ratio) - i.benchmark_pe, 2) AS pe_vs_benchmark
FROM dim_industries i
LEFT JOIN nse500_companies n ON i.industry = n.industry
GROUP BY i.sector_group, i.industry, i.benchmark_pe
ORDER BY pe_vs_benchmark DESC;
