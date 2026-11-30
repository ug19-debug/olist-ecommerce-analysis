-- =====================================================================
-- 04 · Late delivery rate and delivery time by customer state
-- Question: Where are deliveries late?
-- Result  : North-east worst: MA 19.6%, CE 15.4%, BA 14.0% vs SP 5.9%.
--           RJ: 12,310 orders, 13.5% late ≈ 1,660 late orders (~21% of all late orders).
--           PA is slowest (23.7 days) but only 12.4% late: estimates there already allow for distance.
-- =====================================================================

SELECT
    c.customer_state                                        AS state,
    COUNT(*)                                                AS delivered_orders,
    ROUND(100 * AVG(o.order_delivered_customer_date > o.order_estimated_delivery_date), 1) AS pct_late,
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)), 1)   AS avg_days_to_deliver
FROM olist_orders_dataset o
JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_delivered_customer_date <> ''
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY c.customer_state
HAVING COUNT(*) >= 500     -- HAVING filters after grouping: drops states too small to compare
ORDER BY pct_late DESC;
