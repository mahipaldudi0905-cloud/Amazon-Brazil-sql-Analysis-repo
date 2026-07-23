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
