-- =====================================================================
-- 06 · Repeat rate by whether the customer's FIRST order was late
-- Question: Does a late first order reduce the chance of buying again?
-- Result  : on time 85,497 customers → 3.04% repeat
--           late     7,599 customers → 2.50% repeat
--           ~18% lower; two-proportion z-test z ≈ 2.6, p < 0.01.
--           Real but small (~40 customers). Possible confounder: late orders
--           cluster in far-off states. Next check: rerun for SP only
--           (add  AND c.customer_state = 'SP'  to the WHERE clause).
-- Note    : customer total (93,096) is slightly below query 05 because
--           orders with no delivery date are excluded here.
-- =====================================================================

WITH cust_orders AS (
    SELECT
        c.customer_unique_id,
        (o.order_delivered_customer_date > o.order_estimated_delivery_date) AS is_late,
        -- number each customer's orders 1, 2, 3... by purchase date
        ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id
                           ORDER BY o.order_purchase_timestamp) AS order_rank,
        -- each customer's total orders, repeated on every row
        COUNT(*)     OVER (PARTITION BY c.customer_unique_id)   AS n_orders
    FROM olist_orders_dataset o
    JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_delivered_customer_date <> ''
      AND o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp <  '2018-09-01'
)
SELECT
    CASE WHEN is_late = 1 THEN 'late' ELSE 'on time' END AS first_order,
    COUNT(*)                          AS customers,
    ROUND(100 * AVG(n_orders > 1), 2) AS pct_repeat
FROM cust_orders
WHERE order_rank = 1        -- keep only each customer's first order
GROUP BY first_order;
