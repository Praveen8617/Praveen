-- ============================================================================
-- Week 1 — Day 1: SQL Fundamentals (SELECT, FROM, WHERE)
-- Practice Project: ML Pipeline with MLflow
-- Datasets: NSE 500 (synthetic, 500 rows) + Superstore Sales (9,994 rows)
-- Database: week-1/data/week1_analytics.db (SQLite 3.x)
-- ============================================================================

-- Q1: Preview NSE 500 table (Project Task: verify SELECT * on both tables)
SELECT *
FROM nse500_companies
LIMIT 10;

-- Q2: Preview Superstore Orders table
SELECT *
FROM superstore_orders
LIMIT 10;

-- Q3: Verify row counts for both core datasets match source CSVs
SELECT 'nse500_companies' AS table_name, COUNT(*) AS row_count FROM nse500_companies
UNION ALL
SELECT 'superstore_orders' AS table_name, COUNT(*) AS row_count FROM superstore_orders;

-- Q4: Filter NSE 500 large-cap, high-ROE IT or Pharma stocks (WHERE + AND + IN)
SELECT symbol, company_name, industry, market_cap_cr, pe_ratio, roe_pct
FROM nse500_companies
WHERE industry IN ('IT', 'Pharma')
  AND market_cap_cr >= 20000
  AND roe_pct >= 15.0
ORDER BY market_cap_cr DESC;

-- Q5: Filter NSE 500 stocks with high leverage OR stretched valuation (WHERE + OR)
SELECT symbol, company_name, industry, pe_ratio, debt_to_equity, roe_pct
FROM nse500_companies
WHERE debt_to_equity > 1.5
   OR pe_ratio > 45.0
ORDER BY pe_ratio DESC
LIMIT 15;

-- Q6: Exclude Banking & Metals using NOT IN, filter mid-cap range (NOT + BETWEEN)
SELECT symbol, company_name, industry, market_cap_cr, last_price_inr
FROM nse500_companies
WHERE industry NOT IN ('Banking', 'Metals')
  AND market_cap_cr BETWEEN 5000 AND 15000
ORDER BY market_cap_cr DESC
LIMIT 15;

-- Q7: Pattern matching with LIKE on Superstore product names (Chairs / Tables)
SELECT order_id, order_date, region, category, sub_category, product_name, sales, profit
FROM superstore_orders
WHERE product_name LIKE '%Chair%'
   OR product_name LIKE '%Table%'
ORDER BY sales DESC
LIMIT 15;

-- Q8: High-value profitable Technology orders in West or East (AND + IN + comparison)
-- Exported to: high_value_orders_export.csv
SELECT order_id, order_date, customer_name, segment, city, state, region,
       sub_category, product_name, sales, quantity, discount, profit
FROM superstore_orders
WHERE category = 'Technology'
  AND region IN ('West', 'East')
  AND sales >= 500
  AND profit > 0
ORDER BY sales DESC;

-- Q9: Data quality check using IS NULL (verify completeness of key numeric fields)
SELECT
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS null_order_id,
    SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS null_order_date,
    SUM(CASE WHEN sales IS NULL THEN 1 ELSE 0 END) AS null_sales,
    SUM(CASE WHEN profit IS NULL THEN 1 ELSE 0 END) AS null_profit,
    SUM(CASE WHEN postal_code IS NULL THEN 1 ELSE 0 END) AS null_postal_code
FROM superstore_orders;

-- Q10: Find loss-making orders with heavy discounting (WHERE + AND + NOT)
SELECT order_id, order_date, region, category, sub_category, sales, discount, profit
FROM superstore_orders
WHERE profit < 0
  AND discount >= 0.30
  AND NOT segment = 'Home Office'
ORDER BY profit ASC
LIMIT 15;

-- Q11: Orders placed in Q4 2017 using BETWEEN on ISO dates
SELECT order_id, order_date, region, segment, sales, profit
FROM superstore_orders
WHERE order_date BETWEEN '2017-10-01' AND '2017-12-31'
ORDER BY order_date ASC, sales DESC
LIMIT 15;

-- Q12: NSE 500 stocks trading within 10% of their 52-week high (derived expression in WHERE)
SELECT symbol, company_name, industry, last_price_inr, high_52w,
       ROUND((last_price_inr / high_52w) * 100, 2) AS pct_of_52w_high
FROM nse500_companies
WHERE last_price_inr >= 0.90 * high_52w
  AND pe_ratio IS NOT NULL
ORDER BY pct_of_52w_high DESC
LIMIT 15;
