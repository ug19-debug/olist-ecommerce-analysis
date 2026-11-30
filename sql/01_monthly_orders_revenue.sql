-- =====================================================================
-- 01 · Monthly orders and revenue
-- Question: How have orders and revenue changed over time?
-- Result  : ~R$15.4M revenue, 96.2k orders (AOV ~R$160).
--           Jan–Aug orders +140% YoY, Black Friday Nov 2017 +63% vs Oct,
--           then flat at ~6–7k orders/month through 2018.
-- =====================================================================

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
    COUNT(DISTINCT o.order_id)                       AS orders,   -- DISTINCT: one order can have several items
    ROUND(SUM(i.price + i.freight_value), 0)         AS revenue   -- revenue from items (payments would double-count)
FROM olist_orders_dataset o
JOIN olist_order_items_dataset i
  ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'   -- leave out the nearly empty months at either end
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY month
ORDER BY month;
