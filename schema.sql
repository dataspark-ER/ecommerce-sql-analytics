-- PostgreSQL schema for the synthetic e-commerce dataset.
CREATE TABLE customers (
    customer_id BIGINT PRIMARY KEY,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    phone TEXT,
    city TEXT,
    state TEXT,
    signup_date DATE NOT NULL,
    loyalty_tier TEXT NOT NULL CHECK (loyalty_tier IN ('Standard', 'Silver', 'Gold', 'Platinum'))
);

CREATE TABLE products (
    product_id BIGINT PRIMARY KEY,
    product_name TEXT NOT NULL,
    category TEXT NOT NULL,
    subcategory TEXT NOT NULL,
    brand TEXT NOT NULL,
    unit_price NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
    stock_quantity INTEGER NOT NULL CHECK (stock_quantity >= 0),
    product_status TEXT NOT NULL CHECK (product_status IN ('Active', 'Discontinued'))
);

CREATE TABLE orders (
    order_id BIGINT PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES customers(customer_id),
    order_date DATE NOT NULL,
    order_status TEXT NOT NULL CHECK (order_status IN ('Delivered', 'Cancelled', 'Returned', 'Shipped', 'Processing')),
    shipping_city TEXT,
    shipping_state TEXT,
    shipping_fee NUMERIC(12,2) NOT NULL CHECK (shipping_fee >= 0),
    order_total NUMERIC(12,2) NOT NULL CHECK (order_total >= 0),
    shipped_date DATE,
    delivered_date DATE
);

CREATE TABLE order_items (
    order_item_id BIGINT PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(order_id),
    product_id BIGINT NOT NULL REFERENCES products(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    list_unit_price NUMERIC(12,2) NOT NULL CHECK (list_unit_price >= 0),
    discount_rate NUMERIC(4,2) NOT NULL CHECK (discount_rate BETWEEN 0 AND 1),
    line_total NUMERIC(12,2) NOT NULL CHECK (line_total >= 0)
);

CREATE TABLE payments (
    payment_id BIGINT PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(order_id),
    payment_date DATE NOT NULL,
    payment_method TEXT NOT NULL,
    amount NUMERIC(12,2) NOT NULL CHECK (amount >= 0),
    payment_status TEXT NOT NULL CHECK (payment_status IN ('Successful', 'Failed')),
    transaction_ref TEXT NOT NULL UNIQUE
);

CREATE TABLE returns (
    return_id BIGINT PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(order_id),
    product_id BIGINT NOT NULL REFERENCES products(product_id),
    return_date DATE NOT NULL,
    return_reason TEXT NOT NULL,
    resolution TEXT NOT NULL CHECK (resolution IN ('Refunded', 'Replacement', 'Pending'))
);

-- Common join/filter indexes for the project exercises.
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
CREATE INDEX idx_orders_status_date ON orders(order_status, order_date);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_payments_order_status ON payments(order_id, payment_status);
CREATE INDEX idx_returns_order ON returns(order_id);
