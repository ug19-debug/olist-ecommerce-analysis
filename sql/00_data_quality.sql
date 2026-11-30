-- =====================================================================
-- 00 · Data-quality checks
-- Purpose : confirm the import is complete and find issues that affect
--           the analysis before writing any business queries.
-- Database: olist_dataset (MySQL 8)
-- =====================================================================

USE olist_dataset;

-- 1. Row counts vs the source CSVs
--    Expected: customers 99,441 · orders 99,441 · items 112,650 · products 32,951
--    (products loaded 32,340: 611 blank-category rows were skipped on import)
SELECT 'customers' AS tbl, COUNT(*) AS n_rows FROM olist_customers_dataset   UNION ALL
SELECT 'orders',          COUNT(*)         FROM olist_orders_dataset         UNION ALL
SELECT 'order_items',     COUNT(*)         FROM olist_order_items_dataset    UNION ALL
SELECT 'products',        COUNT(*)         FROM olist_products_dataset;

-- 2. Primary key check: order_id should be unique in orders
SELECT COUNT(*) AS n_rows, COUNT(DISTINCT order_id) AS n_unique_orders
FROM olist_orders_dataset;

-- 3. customer_id vs customer_unique_id
--    customer_id is new for every order, so it overstates the number of customers.
--    customer_unique_id identifies the real person.
SELECT COUNT(DISTINCT customer_id)        AS customer_ids,
       COUNT(DISTINCT customer_unique_id) AS real_customers
FROM olist_customers_dataset;

-- 4. Order status mix: the analysis uses 'delivered' only
SELECT order_status, COUNT(*) AS orders
FROM olist_orders_dataset
GROUP BY order_status
ORDER BY orders DESC;

-- 5. Missing delivery dates among delivered orders
--    (blank strings are checked too, because date columns came in as text)
SELECT COUNT(*) AS delivered_orders,
       SUM(order_delivered_customer_date IS NULL
           OR order_delivered_customer_date = '') AS missing_delivered_date
FROM olist_orders_dataset
WHERE order_status = 'delivered';

-- 6. Date range and orders per month
--    The first and last months are nearly empty, so trends use Jan 2017 – Aug 2018
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM olist_orders_dataset;

SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS month, COUNT(*) AS orders
FROM olist_orders_dataset
GROUP BY month
ORDER BY month;

-- 7. Products with no category (they show as 'unknown' in category analysis)
SELECT SUM(product_category_name IS NULL OR product_category_name = '') AS no_category
FROM olist_products_dataset;

-- 8. Order items whose product is missing from the products table
SELECT COUNT(*) AS items_without_product
FROM olist_order_items_dataset i
LEFT JOIN olist_products_dataset p ON i.product_id = p.product_id
WHERE p.product_id IS NULL;
