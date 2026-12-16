-- ==========================================
-- W18B: Database Functions and Stored Procedures
-- Database: store_w18b
-- ==========================================

CREATE DATABASE IF NOT EXISTS store_w18b;
USE store_w18b;


-- ==========================================
-- 1. CREATE TABLES
-- ==========================================

CREATE TABLE customer (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE item (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL
);

CREATE TABLE purchase (
    id INT AUTO_INCREMENT PRIMARY KEY,
    purchase_time DATETIME NOT NULL,
    customer_id INT NOT NULL,
    item_id INT NOT NULL,
    CONSTRAINT fk_purchase_customer
        FOREIGN KEY (customer_id) REFERENCES customer(id),
    CONSTRAINT fk_purchase_item
        FOREIGN KEY (item_id) REFERENCES item(id)
);


-- ==========================================
-- 2. INSERT CUSTOMERS
-- ==========================================

INSERT INTO customer (username, password, created_at)
VALUES
('robman', 'password123', '2026-01-10 10:00:00'),
('john', 'password456', '2026-02-15 11:00:00'),
('mary', 'password789', '2026-03-20 12:00:00'),
('david', 'password321', '2026-04-25 13:00:00'),
('sarah', 'password654', '2026-05-30 14:00:00');


-- ==========================================
-- 3. INSERT ITEMS
-- ==========================================

INSERT INTO item (name, price)
VALUES
('Laptop', 1200.00),
('Keyboard', 50.00),
('Mouse', 25.00),
('Monitor', 300.00),
('Headphones', 80.00),
('USB Drive', 15.00),
('Webcam', 60.00),
('Printer', 200.00),
('Desk Chair', 150.00),
('Tablet', 450.00);


-- ==========================================
-- 4. INSERT PURCHASES
-- ==========================================

INSERT INTO purchase (purchase_time, customer_id, item_id)
VALUES
('2026-12-01 09:00:00', 1, 1),
('2026-12-01 09:00:00', 1, 2),
('2026-12-02 10:00:00', 2, 3),
('2026-12-02 11:00:00', 2, 4),
('2026-12-03 12:00:00', 3, 5),
('2026-12-03 12:00:00', 3, 6),
('2026-12-04 13:00:00', 4, 7),
('2026-12-04 14:00:00', 4, 8),
('2026-12-05 15:00:00', 5, 9),
('2026-12-05 15:00:00', 5, 10),
('2026-12-06 09:30:00', 1, 3),
('2026-12-06 10:30:00', 2, 5),
('2026-12-07 11:30:00', 3, 7),
('2026-12-07 12:30:00', 4, 9),
('2026-12-08 13:30:00', 5, 1),
('2026-12-09 14:30:00', 1, 4),
('2026-12-10 15:30:00', 2, 6),
('2026-12-11 16:30:00', 3, 8),
('2026-12-12 17:30:00', 4, 10),
('2026-12-13 18:30:00', 5, 2);


-- ==========================================
-- 5. SELECT QUERIES
-- ==========================================

-- Display all customers
SELECT * FROM customer;

-- Display all items
SELECT * FROM item;

-- Display all purchases
SELECT * FROM purchase;

-- Count customers
SELECT COUNT(*) AS total_customers FROM customer;

-- Count items
SELECT COUNT(*) AS total_items FROM item;

-- Count purchases
SELECT COUNT(*) AS total_purchases FROM purchase;


-- ==========================================
-- 6. JOIN QUERIES
-- ==========================================

-- Display purchases with customer usernames and item names

SELECT
    customer.username,
    item.name AS item_name,
    purchase.purchase_time
FROM purchase
JOIN customer
    ON purchase.customer_id = customer.id
JOIN item
    ON purchase.item_id = item.id;


-- Display the five most recent purchases

SELECT
    customer.username,
    item.name AS item_name,
    purchase.purchase_time
FROM purchase
JOIN customer
    ON purchase.customer_id = customer.id
JOIN item
    ON purchase.item_id = item.id
ORDER BY purchase.purchase_time DESC
LIMIT 5;


-- Count purchases for each customer

SELECT
    customer.username,
    COUNT(purchase.id) AS total_purchases
FROM customer
LEFT JOIN purchase
    ON customer.id = purchase.customer_id
GROUP BY customer.id, customer.username;


-- ==========================================
-- 7. STORED PROCEDURES
-- ==========================================

-- Procedure 1: Display the five most recent purchases

CREATE PROCEDURE five_recent_purchases()
SELECT
    customer.username,
    item.name AS item_name,
    purchase.purchase_time
FROM purchase
JOIN customer
    ON purchase.customer_id = customer.id
JOIN item
    ON purchase.item_id = item.id
ORDER BY purchase.purchase_time DESC
LIMIT 5;


-- Procedure 2: Count purchases for a specific customer

CREATE PROCEDURE customer_purchases(IN p_customer_id INT)
SELECT
    customer.username,
    COUNT(purchase.id) AS total_purchases
FROM customer
LEFT JOIN purchase
    ON customer.id = purchase.customer_id
WHERE customer.id = p_customer_id
GROUP BY customer.id, customer.username;


-- Procedure 3: Calculate total spending on a specific date

CREATE PROCEDURE total_spending_by_date(IN p_date DATE)
SELECT
    DATE(purchase.purchase_time) AS purchase_date,
    SUM(item.price) AS total_spending
FROM purchase
JOIN item
    ON purchase.item_id = item.id
WHERE DATE(purchase.purchase_time) = p_date
GROUP BY DATE(purchase.purchase_time);


-- Procedure 4: Calculate average spending for a customer on a specific date

CREATE PROCEDURE average_spending_by_date_customer(
    IN p_date DATE,
    IN p_customer_id INT
)
SELECT
    customer.username,
    DATE(purchase.purchase_time) AS purchase_date,
    AVG(item.price) AS average_spending
FROM purchase
JOIN customer
    ON purchase.customer_id = customer.id
JOIN item
    ON purchase.item_id = item.id
WHERE DATE(purchase.purchase_time) = p_date
AND customer.id = p_customer_id
GROUP BY customer.username, DATE(purchase.purchase_time);


-- ==========================================
-- 8. CALL STORED PROCEDURES
-- ==========================================

-- Display the five most recent purchases
CALL five_recent_purchases();

-- Count purchases for robman
CALL customer_purchases(1);

-- Count purchases for john
CALL customer_purchases(2);

-- Count purchases for mary
CALL customer_purchases(3);

-- Calculate total spending on December 1, 2026
CALL total_spending_by_date('2026-12-01');

-- Calculate average spending for robman on December 1, 2026
CALL average_spending_by_date_customer('2026-12-01', 1);


-- ==========================================
-- END OF W18B QUERIES
-- ==========================================