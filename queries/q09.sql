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
