-- Q4. Customer who has spent the most money across all their orders
-- Dialect: MySQL 8

SELECT
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    COUNT(DISTINCT o.order_id)      AS total_orders,
    ROUND(SUM(op.payment_value), 2) AS total_spent
FROM order_payments op
JOIN orders    o ON o.order_id    = op.order_id
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id, c.customer_city, c.customer_state
ORDER BY total_spent DESC
LIMIT 10;
