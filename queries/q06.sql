-- Q6. Total number of orders placed by each customer, broken down by state
-- Dialect: MySQL 8

SELECT
    c.customer_state,
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_state, c.customer_unique_id
ORDER BY c.customer_state, total_orders DESC;
