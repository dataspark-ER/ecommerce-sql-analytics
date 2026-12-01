-- Run this in MySQL Workbench after enabling LOCAL INFILE on the server
-- and in the Workbench connection. `customers` is intentionally excluded:
-- it has already been imported.
USE ecommerce_analytics;

LOAD DATA LOCAL INFILE 'C:/Users/elakk/OneDrive/Documents/ChatGPT/python/ecommerce_sql_project/data/products.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Users/elakk/OneDrive/Documents/ChatGPT/python/ecommerce_sql_project/data/orders.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(order_id, customer_id, order_date, order_status, shipping_city, shipping_state,
 shipping_fee, order_total, @shipped_date, @delivered_date)
SET shipped_date = NULLIF(@shipped_date, ''),
    delivered_date = NULLIF(@delivered_date, '');

LOAD DATA LOCAL INFILE 'C:/Users/elakk/OneDrive/Documents/ChatGPT/python/ecommerce_sql_project/data/order_items.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Users/elakk/OneDrive/Documents/ChatGPT/python/ecommerce_sql_project/data/payments.csv'
INTO TABLE payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Users/elakk/OneDrive/Documents/ChatGPT/python/ecommerce_sql_project/data/returns.csv'
INTO TABLE `returns`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

-- Verify imported row counts.
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'returns', COUNT(*) FROM `returns`;
