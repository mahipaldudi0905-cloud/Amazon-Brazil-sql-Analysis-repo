-- Q8. Top 5 product categories by total revenue
-- Dialect: MySQL 8

SELECT
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS cat,
    COUNT(DISTINCT oi.order_id)         AS total_orders,
    COUNT(*)                            AS items_sold,
    ROUND(SUM(oi.price), 2)             AS total_revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN product_category_name_translation t
       ON t.product_category_name = p.product_category_name
GROUP BY cat
ORDER BY total_revenue DESC
LIMIT 5;
