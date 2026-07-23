-- ============================================================
-- Amazon Brazil - E-Commerce SQL Analysis
-- All 14 queries | Dialect: MySQL 8
-- ============================================================

USE amazon;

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

-- Q3. Most used payment method and average order value per payment type
-- Dialect: MySQL 8

SELECT
    payment_type,
    COUNT(*)                              AS times_used,
    COUNT(DISTINCT order_id)              AS orders_count,
    ROUND(SUM(payment_value), 2)          AS total_value,
    ROUND(AVG(payment_value), 2)          AS avg_order_value,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_transactions
FROM order_payments
GROUP BY payment_type
ORDER BY times_used DESC;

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

-- Q8. Top 5 product categories by total revenue
-- Dialect: MySQL 8

SELECT
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS cat,
    COUNT(DISTINCT oi.order_id)         AS total_orders,
    COUNT(*)                            AS items_sold,
    ROUND(SUM(oi.price), 2)             AS total_revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN product_category_name_translation t
       ON t.product_category_name = p.product_category_name
GROUP BY cat
ORDER BY total_revenue DESC
LIMIT 5;

-- Q9. Median delivery time (days) between order placement and delivery
-- Dialect: MySQL 8

SELECT ROUND(AVG(delivery_days), 2) AS median_delivery_days
FROM (
    SELECT
        DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) AS delivery_days,
        ROW_NUMBER() OVER (ORDER BY DATEDIFF(o.order_delivered_customer_date,
                                             o.order_purchase_timestamp)) AS rn,
        COUNT(*) OVER () AS total_rows
    FROM orders o
    WHERE o.order_delivered_customer_date IS NOT NULL
      AND o.order_status = 'delivered'
) x
WHERE rn IN (FLOOR((total_rows + 1) / 2), CEIL((total_rows + 1) / 2));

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

-- Q11. Sellers who fulfilled more orders than the platform average
-- Dialect: MySQL 8

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders
FROM order_items oi
JOIN sellers s ON s.seller_id = oi.seller_id
GROUP BY s.seller_id, s.seller_city, s.seller_state
HAVING COUNT(DISTINCT oi.order_id) > (
    SELECT AVG(order_cnt)
    FROM (
        SELECT COUNT(DISTINCT order_id) AS order_cnt
        FROM order_items
        GROUP BY seller_id
    ) AS seller_totals
)
ORDER BY total_orders DESC;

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

-- Q14. Month with the highest number of orders placed
-- Dialect: MySQL 8

SELECT
    SUBSTR(o.order_purchase_timestamp, 1, 7) AS order_month,
    COUNT(DISTINCT o.order_id)               AS total_orders
FROM orders o
GROUP BY SUBSTR(o.order_purchase_timestamp, 1, 7)
ORDER BY total_orders DESC;

