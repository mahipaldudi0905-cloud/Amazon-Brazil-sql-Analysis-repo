-- Q13. Customers who placed orders but never left a review
-- Dialect: MySQL 8

SELECT
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE NOT EXISTS (
    SELECT 1
    FROM order_reviews r
    WHERE r.order_id = o.order_id
)
GROUP BY c.customer_unique_id, c.customer_city, c.customer_state
ORDER BY total_orders DESC;
