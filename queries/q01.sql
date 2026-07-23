-- Q1. Total number of orders fulfilled by each seller state
-- Dialect: MySQL 8

SELECT
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders
FROM order_items oi
JOIN sellers s
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_state
ORDER BY total_orders DESC;
