-- ============================================================================
-- Week 1 — Day 3: SQL Aggregations — GROUP BY & HAVING
-- Practice Project: ML Pipeline with MLflow
-- Datasets: Superstore Sales (9,994 rows) + NSE 500 (500 rows)
-- Database: week-1/data/week1_analytics.db (SQLite 3.50.4)
-- ============================================================================

-- Q1: Overall executive KPI summary across Superstore (COUNT, SUM, AVG, MIN, MAX)
SELECT COUNT(*) AS total_order_lines,
       COUNT(DISTINCT order_id) AS unique_orders,
       COUNT(DISTINCT customer_id) AS unique_customers,
       SUM(quantity) AS total_units_sold,
       ROUND(SUM(sales), 2) AS total_revenue,
       ROUND(SUM(profit), 2) AS total_profit,
       ROUND(AVG(sales), 2) AS avg_line_sales,
       ROUND(MIN(sales), 2) AS min_line_sales,
       ROUND(MAX(sales), 2) AS max_line_sales,
       ROUND(SUM(profit) * 100.0 / SUM(sales), 2) AS profit_margin_pct
FROM superstore_orders;

-- Q2: Regional KPIs — Revenue, Quantity, Profit, Margin by Region
-- Exported to: regional_kpis_export.csv
SELECT region,
       COUNT(DISTINCT order_id) AS unique_orders,
       SUM(quantity) AS total_quantity,
       ROUND(SUM(sales), 2) AS total_revenue,
       ROUND(SUM(profit), 2) AS total_profit,
       ROUND(AVG(discount) * 100, 2) AS avg_discount_pct,
       ROUND(SUM(profit) * 100.0 / SUM(sales), 2) AS profit_margin_pct
FROM superstore_orders
GROUP BY region
ORDER BY total_revenue DESC;

-- Q3: Revenue & Margin grouped by Region and Category
SELECT region,
       category,
       COUNT(*) AS line_items,
       SUM(quantity) AS units_sold,
       ROUND(SUM(sales), 2) AS total_revenue,
       ROUND(SUM(profit), 2) AS total_profit,
       ROUND(SUM(profit) * 100.0 / SUM(sales), 2) AS profit_margin_pct
FROM superstore_orders
GROUP BY region, category
ORDER BY region, total_revenue DESC;

-- Q4: Top 10 Products by Sales Quantity (Project Task deliverable)
SELECT p.product_id,
       p.product_name,
       p.category,
       p.sub_category,
       SUM(o.quantity) AS total_quantity,
       ROUND(SUM(o.sales), 2) AS total_revenue,
       ROUND(SUM(o.profit), 2) AS total_profit
FROM superstore_orders o
INNER JOIN dim_products p ON o.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category, p.sub_category
ORDER BY total_quantity DESC, total_revenue DESC
LIMIT 10;

-- Q5: Filter low-revenue or loss-making sub-categories using HAVING
SELECT category,
       sub_category,
       COUNT(*) AS line_items,
       ROUND(SUM(sales), 2) AS total_revenue,
       ROUND(SUM(profit), 2) AS total_profit,
       ROUND(AVG(discount) * 100, 2) AS avg_discount_pct
FROM superstore_orders
GROUP BY category, sub_category
HAVING SUM(sales) < 100000 OR SUM(profit) < 0
ORDER BY total_profit ASC;

-- Q6: Monthly revenue aggregation grouped by Year-Month (d.year_month)
SELECT d.year_month,
       COUNT(DISTINCT o.order_id) AS orders,
       SUM(o.quantity) AS units_sold,
       ROUND(SUM(o.sales), 2) AS monthly_revenue,
       ROUND(SUM(o.profit), 2) AS monthly_profit
FROM superstore_orders o
INNER JOIN dim_dates d ON o.order_date = d.date_key
GROUP BY d.year_month
ORDER BY d.year_month;

-- Q7: NSE 500 Industry Summary (COUNT, SUM, AVG, MIN, MAX)
SELECT industry,
       COUNT(*) AS company_count,
       ROUND(SUM(market_cap_cr), 2) AS total_mcap_cr,
       ROUND(AVG(market_cap_cr), 2) AS avg_mcap_cr,
       ROUND(AVG(pe_ratio), 2) AS avg_pe,
       ROUND(MIN(roe_pct), 2) AS min_roe_pct,
       ROUND(MAX(roe_pct), 2) AS max_roe_pct,
       ROUND(AVG(debt_to_equity), 2) AS avg_debt_to_equity
FROM nse500_companies
GROUP BY industry
ORDER BY total_mcap_cr DESC;

-- Q8: NSE 500 industries with average ROE above 15% and at least 45 companies (HAVING)
SELECT industry,
       COUNT(*) AS company_count,
       ROUND(AVG(roe_pct), 2) AS avg_roe_pct,
       ROUND(AVG(pe_ratio), 2) AS avg_pe_ratio
FROM nse500_companies
GROUP BY industry
HAVING COUNT(*) >= 45 AND AVG(roe_pct) >= 15.0
ORDER BY avg_roe_pct DESC;

-- Q9: Window Function — Monthly revenue with cumulative running SUM() OVER() and MoM growth
WITH monthly_sales AS (
    SELECT d.year_month,
           ROUND(SUM(o.sales), 2) AS monthly_revenue
    FROM superstore_orders o
    INNER JOIN dim_dates d ON o.order_date = d.date_key
    GROUP BY d.year_month
)
SELECT year_month,
       monthly_revenue,
       ROUND(LAG(monthly_revenue) OVER (ORDER BY year_month), 2) AS prev_month_revenue,
       ROUND(
           (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY year_month)) * 100.0
           / NULLIF(LAG(monthly_revenue) OVER (ORDER BY year_month), 0),
           2
       ) AS mom_growth_pct,
       ROUND(
           SUM(monthly_revenue) OVER (ORDER BY year_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW),
           2
       ) AS cumulative_revenue
FROM monthly_sales
ORDER BY year_month;
