-- Q11. Sellers who fulfilled more orders than the platform average
-- Dialect: MySQL 8

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders
FROM order_items oi
JOIN sellers s ON s.seller_id = oi.seller_id
GROUP BY s.seller_id, s.seller_city, s.seller_state
HAVING COUNT(DISTINCT oi.order_id) > (
    SELECT AVG(order_cnt)
    FROM (
        SELECT COUNT(DISTINCT order_id) AS order_cnt
        FROM order_items
        GROUP BY seller_id
    ) AS seller_totals
)
ORDER BY total_orders DESC;
