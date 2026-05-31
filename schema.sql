-- ============================================================
--   E-COMMERCE DATABASE SCHEMA
--   Task 1: Database Setup and Schema Design
--   SQL Developer Internship - ElevateLabs
-- ============================================================

-- Create and select database
CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

-- ============================================================
-- TABLE 1: customers
-- ============================================================
CREATE TABLE customers (
    customer_id   INT          NOT NULL AUTO_INCREMENT,
    first_name    VARCHAR(50)  NOT NULL,
    last_name     VARCHAR(50)  NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    phone         VARCHAR(15),
    created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_customers PRIMARY KEY (customer_id)
);

-- ============================================================
-- TABLE 2: addresses
-- ============================================================
CREATE TABLE addresses (
    address_id    INT          NOT NULL AUTO_INCREMENT,
    customer_id   INT          NOT NULL,
    street        VARCHAR(150) NOT NULL,
    city          VARCHAR(60)  NOT NULL,
    state         VARCHAR(60)  NOT NULL,
    postal_code   VARCHAR(10)  NOT NULL,
    country       VARCHAR(50)  NOT NULL DEFAULT 'India',
    is_default    TINYINT(1)   NOT NULL DEFAULT 0,
    CONSTRAINT pk_addresses    PRIMARY KEY (address_id),
    CONSTRAINT fk_addr_cust    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE 3: categories
-- ============================================================
CREATE TABLE categories (
    category_id   INT          NOT NULL AUTO_INCREMENT,
    name          VARCHAR(80)  NOT NULL UNIQUE,
    description   TEXT,
    CONSTRAINT pk_categories   PRIMARY KEY (category_id)
);

-- ============================================================
-- TABLE 4: products
-- ============================================================
CREATE TABLE products (
    product_id    INT            NOT NULL AUTO_INCREMENT,
    category_id   INT            NOT NULL,
    name          VARCHAR(150)   NOT NULL,
    description   TEXT,
    price         DECIMAL(10,2)  NOT NULL CHECK (price >= 0),
    stock_qty     INT            NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    created_at    DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_products      PRIMARY KEY (product_id),
    CONSTRAINT fk_prod_cat      FOREIGN KEY (category_id)
        REFERENCES categories(category_id) ON DELETE RESTRICT
);

-- ============================================================
-- TABLE 5: orders
-- ============================================================
CREATE TABLE orders (
    order_id      INT            NOT NULL AUTO_INCREMENT,
    customer_id   INT            NOT NULL,
    address_id    INT            NOT NULL,
    order_date    DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status        ENUM('pending','processing','shipped','delivered','cancelled')
                                 NOT NULL DEFAULT 'pending',
    total_amount  DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
    CONSTRAINT pk_orders        PRIMARY KEY (order_id),
    CONSTRAINT fk_ord_cust      FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id) ON DELETE RESTRICT,
    CONSTRAINT fk_ord_addr      FOREIGN KEY (address_id)
        REFERENCES addresses(address_id) ON DELETE RESTRICT
);

-- ============================================================
-- TABLE 6: order_items  (junction table — Order ↔ Product)
-- ============================================================
CREATE TABLE order_items (
    order_id      INT            NOT NULL,
    product_id    INT            NOT NULL,
    quantity      INT            NOT NULL CHECK (quantity > 0),
    unit_price    DECIMAL(10,2)  NOT NULL CHECK (unit_price >= 0),
    CONSTRAINT pk_order_items   PRIMARY KEY (order_id, product_id),   -- composite PK
    CONSTRAINT fk_oi_order      FOREIGN KEY (order_id)
        REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_oi_product    FOREIGN KEY (product_id)
        REFERENCES products(product_id) ON DELETE RESTRICT
);

-- ============================================================
-- TABLE 7: payments
-- ============================================================
CREATE TABLE payments (
    payment_id    INT            NOT NULL AUTO_INCREMENT,
    order_id      INT            NOT NULL UNIQUE,          -- 1-to-1 with orders
    method        ENUM('credit_card','debit_card','upi','net_banking','cod')
                                 NOT NULL,
    status        ENUM('pending','completed','failed','refunded')
                                 NOT NULL DEFAULT 'pending',
    paid_at       DATETIME,
    amount        DECIMAL(10,2)  NOT NULL CHECK (amount >= 0),
    CONSTRAINT pk_payments      PRIMARY KEY (payment_id),
    CONSTRAINT fk_pay_order     FOREIGN KEY (order_id)
        REFERENCES orders(order_id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE 8: reviews
-- ============================================================
CREATE TABLE reviews (
    review_id     INT            NOT NULL AUTO_INCREMENT,
    product_id    INT            NOT NULL,
    customer_id   INT            NOT NULL,
    rating        TINYINT        NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment       TEXT,
    reviewed_at   DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_reviews       PRIMARY KEY (review_id),
    CONSTRAINT uq_review        UNIQUE (product_id, customer_id),     -- one review per customer per product
    CONSTRAINT fk_rev_prod      FOREIGN KEY (product_id)
        REFERENCES products(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_rev_cust      FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id) ON DELETE CASCADE
);

-- ============================================================
-- SAMPLE DATA
-- ============================================================

INSERT INTO categories (name, description) VALUES
  ('Electronics',  'Gadgets, phones, laptops and accessories'),
  ('Clothing',     'Men and women fashion apparel'),
  ('Books',        'Academic and recreational reading material'),
  ('Home & Kitchen','Appliances and household essentials');

INSERT INTO customers (first_name, last_name, email, phone) VALUES
  ('Arjun',  'Sharma',  'arjun.sharma@email.com',  '9876543210'),
  ('Priya',  'Nair',    'priya.nair@email.com',    '9123456780'),
  ('Rahul',  'Verma',   'rahul.verma@email.com',   '9001234567');

INSERT INTO addresses (customer_id, street, city, state, postal_code, is_default) VALUES
  (1, '12 MG Road',        'Bengaluru', 'Karnataka', '560001', 1),
  (2, '45 Anna Salai',     'Chennai',   'Tamil Nadu', '600002', 1),
  (3, '8 Connaught Place', 'New Delhi', 'Delhi',      '110001', 1);

INSERT INTO products (category_id, name, price, stock_qty) VALUES
  (1, 'Wireless Bluetooth Headphones', 1999.00, 50),
  (1, 'USB-C Fast Charger 65W',         799.00, 120),
  (2, 'Cotton Crew-Neck T-Shirt',        499.00, 200),
  (3, 'MySQL in a Nutshell',             649.00,  30),
  (4, 'Stainless Steel Water Bottle',    349.00,  80);

INSERT INTO orders (customer_id, address_id, status, total_amount) VALUES
  (1, 1, 'delivered', 2798.00),
  (2, 2, 'processing', 649.00),
  (3, 3, 'pending',   1148.00);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
  (1, 1, 1, 1999.00),
  (1, 2, 1,  799.00),
  (2, 4, 1,  649.00),
  (3, 3, 1,  499.00),
  (3, 5, 1,  349.00),
  (3, 2, 1,  799.00);

INSERT INTO payments (order_id, method, status, paid_at, amount) VALUES
  (1, 'upi',         'completed', '2025-05-01 10:30:00', 2798.00),
  (2, 'credit_card', 'pending',   NULL,                   649.00),
  (3, 'cod',         'pending',   NULL,                  1148.00);

INSERT INTO reviews (product_id, customer_id, rating, comment) VALUES
  (1, 1, 5, 'Excellent sound quality, very comfortable!'),
  (4, 2, 4, 'Great reference book for SQL beginners.');

-- ============================================================
-- USEFUL QUERIES TO VERIFY THE SCHEMA
-- ============================================================

-- Q1: All orders with customer name and status
SELECT o.order_id, CONCAT(c.first_name,' ',c.last_name) AS customer,
       o.status, o.total_amount, o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- Q2: Items in each order with product names
SELECT oi.order_id, p.name AS product, oi.quantity, oi.unit_price,
       (oi.quantity * oi.unit_price) AS line_total
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id;

-- Q3: Average rating per product
SELECT p.name, ROUND(AVG(r.rating),1) AS avg_rating, COUNT(*) AS review_count
FROM reviews r
JOIN products p ON r.product_id = p.product_id
GROUP BY p.product_id;
