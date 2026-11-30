-- =====================================================================
-- 02 · Top 10 product categories by revenue
-- Question: Which categories drive revenue?
-- Result  : No category dominates. The top 10 = ~62% of revenue; #1 is 9.2%.
--           beleza_saude (health & beauty) 9.2% · relogios_presentes (watches & gifts) 8.2%
--           · cama_mesa_banho (bed, bath & table) 8.0% · esporte_lazer (sports & leisure) 7.3%
--           · informatica_acessorios (computer accessories) 6.7%
--           Watches earn R$230/order vs R$132 for bed & bath (which has the most orders).
-- =====================================================================

SELECT
    COALESCE(p.product_category_name, 'unknown')   AS category,
    COUNT(DISTINCT o.order_id)                      AS orders,
    ROUND(SUM(i.price + i.freight_value), 0)        AS revenue,
    -- window function: this category's revenue / total revenue across all categories
    ROUND(100 * SUM(i.price + i.freight_value)
          / SUM(SUM(i.price + i.freight_value)) OVER (), 1) AS pct_of_revenue
FROM olist_orders_dataset o
JOIN olist_order_items_dataset i ON o.order_id = i.order_id
-- LEFT JOIN keeps items whose product is missing from the products table,
-- so total revenue still matches query 01
LEFT JOIN olist_products_dataset p ON i.product_id = p.product_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;
