-- SQL Mini Project: Online Store Database
-- Use in MySQL / MariaDB. For PostgreSQL minor syntax changes might be needed.

-- Drop tables if exist (for re-run)
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- Customers table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    email VARCHAR(100),
    city VARCHAR(50)
);

-- Products table
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

-- Orders table
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Order items (many-to-one with orders)
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    item_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Sample data insertion
INSERT INTO customers VALUES
(1, 'Amit Sharma', 'amit.sharma@example.com', 'Pune'),
(2, 'Sneha Patil', 'sneha.patil@example.com', 'Mumbai'),
(3, 'Rahul Joshi', 'rahul.joshi@example.com', 'Nashik'),
(4, 'Pooja Desai', 'pooja.desai@example.com', 'Pune');

INSERT INTO products VALUES
(201, 'Wireless Mouse', 'Electronics', 599.00),
(202, 'Bluetooth Headphones', 'Electronics', 1299.00),
(203, 'Travel Backpack', 'Accessories', 1599.00),
(204, 'Stainless Water Bottle', 'Home', 399.00);

INSERT INTO orders VALUES
(1001, 1, '2024-01-10', 1798.00),
(1002, 2, '2024-01-11', 1299.00),
(1003, 1, '2024-01-15', 1998.50),
(1004, 4, '2024-02-05', 1998.00);

INSERT INTO order_items VALUES
(1, 1001, 201, 1, 599.00),
(2, 1001, 202, 1, 1199.00),
(3, 1002, 202, 1, 1299.00),
(4, 1003, 203, 1, 1599.50),
(5, 1003, 204, 1, 399.00),
(6, 1004, 203, 1, 1599.00),
(7, 1004, 204, 1, 399.00);

-- Example analytical queries

-- 1. Fetch all orders with customer details and total amount
SELECT o.order_id, o.order_date, c.customer_name, c.city, o.total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.order_date;

-- 2. Total spending by each customer
SELECT c.customer_id, c.customer_name, SUM(oi.item_price * oi.quantity) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;

-- 3. Top selling products by quantity
SELECT p.product_id, p.product_name, SUM(oi.quantity) AS total_qty_sold
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_qty_sold DESC;

-- 4. Monthly revenue (by order_date)
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS month, SUM(o.total_amount) AS revenue
FROM orders o
GROUP BY month
ORDER BY month;

-- 5. Customers with more than 1 order
SELECT c.customer_id, c.customer_name, COUNT(o.order_id) AS orders_count
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 1;

-- 6. Highest order amount
SELECT o.order_id, c.customer_name, o.total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.total_amount DESC
LIMIT 1;

-- 7. Order details (order items) for a given order (example order_id = 1003)
SELECT o.order_id, c.customer_name, p.product_name, oi.quantity, oi.item_price
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_id = 1003;

-- 8. Average order value
SELECT AVG(total_amount) AS avg_order_value FROM orders;

-- 9. Revenue contribution by product category
SELECT p.category, SUM(oi.item_price * oi.quantity) AS revenue_by_category
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY revenue_by_category DESC;

-- 10. Using a subquery: customers who spent above average
SELECT customer_id, customer_name, total_spent FROM (
  SELECT c.customer_id, c.customer_name, SUM(oi.item_price * oi.quantity) AS total_spent
  FROM customers c
  JOIN orders o ON c.customer_id = o.customer_id
  JOIN order_items oi ON o.order_id = oi.order_id
  GROUP BY c.customer_id, c.customer_name
) AS cust_totals
WHERE total_spent > (SELECT AVG(total_spent) FROM (
  SELECT SUM(oi.item_price * oi.quantity) AS total_spent
  FROM orders o JOIN order_items oi ON o.order_id = oi.order_id
  GROUP BY o.customer_id
) AS t);

-- Optional window function example (MySQL 8+)
SELECT customer_id, order_id, total_amount,
       RANK() OVER (PARTITION BY customer_id ORDER BY total_amount DESC) AS order_rank
FROM orders;
