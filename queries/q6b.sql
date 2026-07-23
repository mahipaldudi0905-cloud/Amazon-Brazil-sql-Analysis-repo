-- Q6b. State-level summary of customer order frequency
-- Dialect: MySQL 8

SELECT
    c.customer_state,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers,
    COUNT(DISTINCT o.order_id)           AS total_orders,
    ROUND(1.0 * COUNT(DISTINCT o.order_id)
              / COUNT(DISTINCT c.customer_unique_id), 3) AS orders_per_customer
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_state
ORDER BY total_orders DESC;
