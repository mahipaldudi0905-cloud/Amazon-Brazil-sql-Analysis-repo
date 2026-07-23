-- Q14. Month with the highest number of orders placed
-- Dialect: MySQL 8

SELECT
    SUBSTR(o.order_purchase_timestamp, 1, 7) AS order_month,
    COUNT(DISTINCT o.order_id)               AS total_orders
FROM orders o
GROUP BY SUBSTR(o.order_purchase_timestamp, 1, 7)
ORDER BY total_orders DESC;
