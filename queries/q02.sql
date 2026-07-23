-- Q2. Cumulative revenue per product category over time
-- Dialect: MySQL 8

SELECT
    cat,
    order_date,
    daily_revenue,
    SUM(daily_revenue) OVER (
        PARTITION BY cat
        ORDER BY order_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_revenue
FROM (
    SELECT
        COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS cat,
        DATE(o.order_purchase_timestamp) AS order_date,
        ROUND(SUM(oi.price), 2) AS daily_revenue
    FROM order_items oi
    JOIN orders   o ON o.order_id   = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    LEFT JOIN product_category_name_translation t
           ON t.product_category_name = p.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY cat, DATE(o.order_purchase_timestamp)
) d
ORDER BY cat, order_date;
