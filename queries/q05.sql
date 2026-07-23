-- Q5. Average review score for each product category
-- Dialect: MySQL 8

SELECT
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS cat,
    COUNT(DISTINCT r.review_id)      AS total_reviews,
    ROUND(AVG(r.review_score), 2)    AS avg_review_score
FROM order_reviews r
JOIN order_items oi ON oi.order_id   = r.order_id
JOIN products    p  ON p.product_id  = oi.product_id
LEFT JOIN product_category_name_translation t
       ON t.product_category_name = p.product_category_name
GROUP BY cat
HAVING COUNT(DISTINCT r.review_id) >= 30
ORDER BY avg_review_score DESC;
