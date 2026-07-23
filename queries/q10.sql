-- Q10. Products that have never been ordered
-- Dialect: MySQL 8

SELECT
    p.product_id,
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS cat
FROM products p
LEFT JOIN order_items oi
       ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation t
       ON t.product_category_name = p.product_category_name
WHERE oi.product_id IS NULL
ORDER BY cat, p.product_id;
