-- =====================================================================
-- 03 · Late delivery rate and average delay
-- Question: How many orders arrive late, and by how much?
-- Late    : delivered after the estimated date promised to the customer
-- Result  : 96,203 delivered orders · 7,822 late (8.1%) · 8.9 days late on average
-- =====================================================================

SELECT
    COUNT(*)                                                           AS delivered_orders,
    -- in MySQL a comparison returns 1 or 0, so SUM counts the late orders
    SUM(order_delivered_customer_date > order_estimated_delivery_date) AS late_orders,
    -- ...and AVG gives the late rate directly
    ROUND(100 * AVG(order_delivered_customer_date > order_estimated_delivery_date), 1) AS pct_late,
    -- average delay, counting late orders only
    ROUND(AVG(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date
                   THEN DATEDIFF(order_delivered_customer_date, order_estimated_delivery_date)
              END), 1)                                                 AS avg_days_late
FROM olist_orders_dataset
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date <> ''          -- date columns were imported as text
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-09-01';
