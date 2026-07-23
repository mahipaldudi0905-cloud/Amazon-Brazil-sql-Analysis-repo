-- Q12. Brazilian states with the highest average review score for delivered orders
-- Dialect: MySQL 8

SELECT
    c.customer_state,
    COUNT(DISTINCT r.review_id)   AS total_reviews,
    ROUND(AVG(r.review_score), 3) AS avg_review_score
FROM order_reviews r
JOIN orders    o ON o.order_id    = r.order_id
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY avg_review_score DESC;
