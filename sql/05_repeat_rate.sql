-- =====================================================================
-- 05 · Repeat purchase rate
-- Question: How many customers buy again?
-- Customer: customer_unique_id (customer_id is new for every order)
-- Result  : 93,104 customers · 2,789 repeat customers · 3.00% repeat rate
-- =====================================================================

SELECT
    COUNT(*)                          AS customers,
    SUM(n_orders > 1)                 AS repeat_customers,
    ROUND(100 * AVG(n_orders > 1), 2) AS pct_repeat
FROM (
    -- inner query: number of delivered orders per real customer
    SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
    FROM olist_orders_dataset o
    JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp <  '2018-09-01'
    GROUP BY c.customer_unique_id
) t;
