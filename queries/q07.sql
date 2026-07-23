-- Q7. Sellers registered but never fulfilled a single order
-- Dialect: MySQL 8

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state
FROM sellers s
LEFT JOIN order_items oi
       ON oi.seller_id = s.seller_id
WHERE oi.seller_id IS NULL
ORDER BY s.seller_state, s.seller_city;
