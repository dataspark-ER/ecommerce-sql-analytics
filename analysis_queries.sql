-- E-commerce SQL Analytics Project
-- Database: MySQL 8.0+
-- Run after loading ecommerce_project_v2_full_import.sql.
USE ecommerce_project_v2;

-- 01. Top 10 customers by delivered-order spend
SELECT c.customer_id, c.full_name,
       COUNT(o.order_id) AS delivered_orders,
       ROUND(SUM(o.order_total), 2) AS total_spend
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_id, c.full_name
ORDER BY total_spend DESC
LIMIT 10;

-- 02. Sales and units by product category
SELECT p.category,
       COUNT(DISTINCT o.order_id) AS delivered_orders,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.line_total), 2) AS product_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category
ORDER BY product_revenue DESC;

-- 03. Successful payment amount by payment method
SELECT p.payment_method,
       COUNT(*) AS successful_payments,
       ROUND(SUM(p.amount), 2) AS total_amount
FROM payments p
JOIN orders o ON p.order_id = o.order_id
WHERE p.payment_status = 'Successful'
GROUP BY p.payment_method
ORDER BY total_amount DESC;

-- 04. Returns by reason and category
SELECT r.return_reason, p.category,
       COUNT(*) AS return_count,
       ROUND(SUM(oi.line_total), 2) AS returned_item_value
FROM `returns` r
JOIN products p ON r.product_id = p.product_id
JOIN order_items oi ON r.order_id = oi.order_id AND r.product_id = oi.product_id
JOIN orders o ON r.order_id = o.order_id
GROUP BY r.return_reason, p.category
ORDER BY return_count DESC;

-- 05. Average delivery time by state
SELECT shipping_state,
       COUNT(*) AS delivered_orders,
       ROUND(AVG(DATEDIFF(delivered_date, order_date)), 1) AS avg_delivery_days
FROM orders
WHERE order_status = 'Delivered' AND delivered_date IS NOT NULL
GROUP BY shipping_state
ORDER BY avg_delivery_days;

-- 06. One-time versus repeat customer summary
WITH customer_order_summary AS (
    SELECT customer_id, COUNT(*) AS order_count, SUM(order_total) AS total_spend
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
)
SELECT CASE WHEN order_count = 1 THEN 'One-time customer' ELSE 'Repeat customer' END AS customer_type,
       COUNT(*) AS customer_count,
       SUM(order_count) AS delivered_orders,
       ROUND(AVG(total_spend), 2) AS avg_spend_per_customer
FROM customer_order_summary
GROUP BY customer_type
ORDER BY customer_count DESC;

-- 07. Monthly delivered sales trend
SELECT DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
       COUNT(*) AS delivered_orders,
       ROUND(SUM(order_total), 2) AS total_sales
FROM orders
WHERE order_status = 'Delivered'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;

-- 08. Top 10 products by units sold
SELECT p.product_id, p.product_name, p.category,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.line_total), 2) AS product_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.product_id, p.product_name, p.category
ORDER BY units_sold DESC
LIMIT 10;

-- 09. Return-line rate by category
SELECT p.category,
       COUNT(DISTINCT oi.order_item_id) AS order_lines,
       COUNT(DISTINCT r.return_id) AS returned_lines,
       ROUND(100.0 * COUNT(DISTINCT r.return_id) /
             NULLIF(COUNT(DISTINCT oi.order_item_id), 0), 2) AS return_rate_percent
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN `returns` r ON r.order_id = oi.order_id AND r.product_id = oi.product_id
WHERE o.order_status IN ('Delivered', 'Returned')
GROUP BY p.category
ORDER BY return_rate_percent DESC;

-- 10. Payment failure rate by method
SELECT payment_method,
       COUNT(*) AS total_attempts,
       SUM(CASE WHEN payment_status = 'Failed' THEN 1 ELSE 0 END) AS failed_attempts,
       ROUND(100.0 * SUM(CASE WHEN payment_status = 'Failed' THEN 1 ELSE 0 END) /
             COUNT(*), 2) AS failure_rate_percent
FROM payments
GROUP BY payment_method
ORDER BY failure_rate_percent DESC;

-- 11. Top 3 products by revenue within each category
WITH product_sales AS (
    SELECT p.category, p.product_id, p.product_name,
           SUM(oi.quantity) AS units_sold,
           ROUND(SUM(oi.line_total), 2) AS revenue
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY p.category, p.product_id, p.product_name
), ranked_products AS (
    SELECT product_sales.*,
           RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS category_rank
    FROM product_sales
)
SELECT category, product_id, product_name, units_sold, revenue, category_rank
FROM ranked_products
WHERE category_rank <= 3
ORDER BY category, category_rank;

-- 12. Monthly revenue and cumulative revenue
WITH monthly_sales AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m-01') AS sales_month,
           SUM(order_total) AS monthly_revenue
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY DATE_FORMAT(order_date, '%Y-%m-01')
)
SELECT sales_month,
       ROUND(monthly_revenue, 2) AS monthly_revenue,
       ROUND(SUM(monthly_revenue) OVER (
           ORDER BY sales_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ), 2) AS cumulative_revenue
FROM monthly_sales
ORDER BY sales_month;

-- 13. Reusable monthly sales view
CREATE OR REPLACE VIEW vw_monthly_sales AS
SELECT DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
       COUNT(*) AS delivered_orders,
       ROUND(SUM(order_total), 2) AS total_revenue
FROM orders
WHERE order_status = 'Delivered'
GROUP BY DATE_FORMAT(order_date, '%Y-%m');

SELECT * FROM vw_monthly_sales ORDER BY sales_month;

-- 14. Customer spend segments
WITH customer_spend AS (
    SELECT customer_id, SUM(order_total) AS total_spend
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
)
SELECT CASE
           WHEN total_spend >= 50000 THEN 'High Value'
           WHEN total_spend >= 20000 THEN 'Medium Value'
           ELSE 'Low Value'
       END AS customer_segment,
       COUNT(*) AS customer_count,
       ROUND(AVG(total_spend), 2) AS avg_customer_spend
FROM customer_spend
GROUP BY customer_segment
ORDER BY avg_customer_spend DESC;

-- 15. Products with no delivered sales
SELECT p.product_id, p.product_name, p.category, p.stock_quantity,
       COALESCE(SUM(CASE WHEN o.order_id IS NOT NULL THEN oi.quantity ELSE 0 END), 0)
           AS delivered_units_sold
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id AND o.order_status = 'Delivered'
GROUP BY p.product_id, p.product_name, p.category, p.stock_quantity
HAVING delivered_units_sold = 0
ORDER BY p.stock_quantity DESC;

-- 16. Query plan for a state-level sales query
EXPLAIN
SELECT shipping_state, COUNT(*) AS delivered_orders,
       ROUND(SUM(order_total), 2) AS total_sales
FROM orders
WHERE order_status = 'Delivered'
  AND order_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY shipping_state;

-- 17. Month-over-month revenue change
WITH monthly_sales AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
           SUM(order_total) AS monthly_revenue
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
), sales_with_previous_month AS (
    SELECT sales_month, monthly_revenue,
           LAG(monthly_revenue) OVER (ORDER BY sales_month) AS previous_month_revenue
    FROM monthly_sales
)
SELECT sales_month,
       ROUND(monthly_revenue, 2) AS monthly_revenue,
       ROUND(previous_month_revenue, 2) AS previous_month_revenue,
       ROUND(monthly_revenue - previous_month_revenue, 2) AS revenue_change,
       ROUND(100 * (monthly_revenue - previous_month_revenue) /
             NULLIF(previous_month_revenue, 0), 2) AS growth_percent
FROM sales_with_previous_month
ORDER BY sales_month;

-- 18. Discount impact by category
SELECT p.category,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.list_unit_price), 2) AS sales_at_list_price,
       ROUND(SUM(oi.line_total), 2) AS sales_after_discount,
       ROUND(SUM(oi.quantity * oi.list_unit_price - oi.line_total), 2) AS discount_amount,
       ROUND(100 * SUM(oi.quantity * oi.list_unit_price - oi.line_total) /
             NULLIF(SUM(oi.quantity * oi.list_unit_price), 0), 2) AS discount_percent
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category
ORDER BY discount_amount DESC;

-- 19. Order status distribution
SELECT order_status,
       COUNT(*) AS order_count,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 2) AS percent_of_all_orders
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

-- 20. Cancellation rate by shipping state
SELECT shipping_state,
       COUNT(*) AS total_orders,
       SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
       ROUND(100.0 * SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) /
             COUNT(*), 2) AS cancellation_rate_percent
FROM orders
GROUP BY shipping_state
ORDER BY cancellation_rate_percent DESC;

-- 21. Sales by customer loyalty tier
SELECT c.loyalty_tier,
       COUNT(DISTINCT c.customer_id) AS purchasing_customers,
       COUNT(o.order_id) AS delivered_orders,
       ROUND(AVG(o.order_total), 2) AS average_order_value,
       ROUND(SUM(o.order_total), 2) AS total_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.loyalty_tier
ORDER BY total_revenue DESC;

-- 22. Average basket size
WITH order_baskets AS (
    SELECT o.order_id,
           COUNT(DISTINCT oi.product_id) AS distinct_products,
           SUM(oi.quantity) AS total_units,
           SUM(oi.line_total) AS item_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY o.order_id
)
SELECT COUNT(*) AS delivered_orders,
       ROUND(AVG(distinct_products), 2) AS avg_products_per_order,
       ROUND(AVG(total_units), 2) AS avg_units_per_order,
       ROUND(AVG(item_value), 2) AS avg_item_value_per_order
FROM order_baskets;

-- 23. First-time versus repeat delivered orders by month
WITH ranked_orders AS (
    SELECT order_id, customer_id, order_date, order_total,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id)
               AS customer_order_number
    FROM orders
    WHERE order_status = 'Delivered'
)
SELECT DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
       SUM(CASE WHEN customer_order_number = 1 THEN 1 ELSE 0 END) AS first_time_orders,
       SUM(CASE WHEN customer_order_number > 1 THEN 1 ELSE 0 END) AS repeat_orders,
       COUNT(DISTINCT CASE WHEN customer_order_number = 1 THEN customer_id END)
           AS first_time_customers,
       ROUND(SUM(CASE WHEN customer_order_number > 1 THEN order_total ELSE 0 END), 2)
           AS repeat_order_revenue
FROM ranked_orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;

-- 24. Top brands by delivered sales
SELECT p.brand,
       COUNT(DISTINCT o.order_id) AS delivered_orders,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.line_total), 2) AS revenue
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered'
GROUP BY p.brand
ORDER BY revenue DESC
LIMIT 10;

-- 25. Sales by weekday
SELECT DAYNAME(order_date) AS weekday_name,
       COUNT(*) AS delivered_orders,
       ROUND(SUM(order_total), 2) AS total_revenue,
       ROUND(AVG(order_total), 2) AS average_order_value
FROM orders
WHERE order_status = 'Delivered'
GROUP BY DAYOFWEEK(order_date), DAYNAME(order_date)
ORDER BY DAYOFWEEK(order_date);

-- 26. Delivery delay rate by state (delay threshold: more than 5 days)
SELECT shipping_state,
       COUNT(*) AS delivered_orders,
       ROUND(AVG(DATEDIFF(delivered_date, order_date)), 2) AS avg_delivery_days,
       SUM(CASE WHEN DATEDIFF(delivered_date, order_date) > 5 THEN 1 ELSE 0 END)
           AS delayed_orders,
       ROUND(100.0 * SUM(CASE WHEN DATEDIFF(delivered_date, order_date) > 5 THEN 1 ELSE 0 END)
             / COUNT(*), 2) AS delay_rate_percent
FROM orders
WHERE order_status = 'Delivered' AND delivered_date IS NOT NULL
GROUP BY shipping_state
ORDER BY delay_rate_percent DESC;

-- 27. Top 20 customers by delivered-order lifetime value
WITH customer_ltv AS (
    SELECT c.customer_id, c.full_name, c.loyalty_tier,
           SUM(o.order_total) AS lifetime_value
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'Delivered'
    GROUP BY c.customer_id, c.full_name, c.loyalty_tier
), ranked_customers AS (
    SELECT customer_ltv.*,
           RANK() OVER (ORDER BY lifetime_value DESC) AS customer_rank
    FROM customer_ltv
)
SELECT customer_id, full_name, loyalty_tier,
       ROUND(lifetime_value, 2) AS lifetime_value, customer_rank
FROM ranked_customers
WHERE customer_rank <= 20
ORDER BY customer_rank;

-- 28. Most returned products and reasons
SELECT p.product_id, p.product_name, p.category, r.return_reason,
       COUNT(*) AS return_count
FROM `returns` r
JOIN products p ON r.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category, r.return_reason
ORDER BY return_count DESC
LIMIT 20;

-- 29. Executive KPI summary
WITH order_kpis AS (
    SELECT COUNT(*) AS total_orders,
           SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
           SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
           ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN order_total ELSE 0 END), 2)
               AS delivered_revenue,
           ROUND(AVG(CASE WHEN order_status = 'Delivered' THEN order_total END), 2)
               AS avg_delivered_order_value
    FROM orders
), payment_kpis AS (
    SELECT COUNT(*) AS total_payments,
           SUM(CASE WHEN payment_status = 'Failed' THEN 1 ELSE 0 END) AS failed_payments
    FROM payments
), return_kpis AS (
    SELECT COUNT(*) AS total_returns FROM `returns`
)
SELECT o.total_orders, o.delivered_orders, o.cancelled_orders,
       o.delivered_revenue, o.avg_delivered_order_value,
       p.total_payments, p.failed_payments,
       ROUND(100.0 * p.failed_payments / NULLIF(p.total_payments, 0), 2)
           AS payment_failure_percent,
       r.total_returns
FROM order_kpis o
CROSS JOIN payment_kpis p
CROSS JOIN return_kpis r;

-- 30. Referential-integrity checks; each issue_count should be zero
SELECT 'orders without customer' AS check_name, COUNT(*) AS issue_count
FROM orders o LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'order items without order', COUNT(*)
FROM order_items oi LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'order items without product', COUNT(*)
FROM order_items oi LEFT JOIN products p ON oi.product_id = p.product_id
WHERE p.product_id IS NULL
UNION ALL
SELECT 'payments without order', COUNT(*)
FROM payments pay LEFT JOIN orders o ON pay.order_id = o.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'returns without order', COUNT(*)
FROM `returns` r LEFT JOIN orders o ON r.order_id = o.order_id
WHERE o.order_id IS NULL;

-- 31. Order-total reconciliation; no rows should be returned
WITH item_totals AS (
    SELECT order_id, SUM(line_total) AS items_total
    FROM order_items
    GROUP BY order_id
)
SELECT o.order_id, o.order_total,
       ROUND(COALESCE(i.items_total, 0) + o.shipping_fee, 2) AS calculated_total,
       ROUND(o.order_total - (COALESCE(i.items_total, 0) + o.shipping_fee), 2) AS difference
FROM orders o
LEFT JOIN item_totals i ON o.order_id = i.order_id
WHERE ABS(o.order_total - (COALESCE(i.items_total, 0) + o.shipping_fee)) > 0.01
LIMIT 20;

-- 32. RFM customer segmentation
WITH rfm_base AS (
    SELECT c.customer_id, c.full_name,
           DATEDIFF((SELECT MAX(order_date) FROM orders), MAX(o.order_date)) AS recency_days,
           COUNT(o.order_id) AS frequency,
           SUM(o.order_total) AS monetary_value
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'Delivered'
    GROUP BY c.customer_id, c.full_name
), rfm_scores AS (
    SELECT customer_id, full_name, recency_days, frequency, monetary_value,
           NTILE(4) OVER (ORDER BY recency_days DESC) AS recency_score,
           NTILE(4) OVER (ORDER BY frequency) AS frequency_score,
           NTILE(4) OVER (ORDER BY monetary_value) AS monetary_score
    FROM rfm_base
)
SELECT CASE
           WHEN recency_score >= 3 AND frequency_score >= 3 AND monetary_score >= 3
               THEN 'High-value active'
           WHEN recency_score >= 3 THEN 'Recently active'
           WHEN recency_score <= 2 AND frequency_score <= 2 THEN 'Needs re-engagement'
           ELSE 'Regular'
       END AS customer_segment,
       COUNT(*) AS customers,
       ROUND(AVG(monetary_value), 2) AS avg_customer_spend
FROM rfm_scores
GROUP BY customer_segment
ORDER BY customers DESC;
