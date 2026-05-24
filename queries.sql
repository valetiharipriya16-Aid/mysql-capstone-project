CREATE DATABASE shop_db;
USE shop_db;

-- =========================
-- TABLE CREATION
-- =========================

CREATE TABLE customers(
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    city VARCHAR(50) NOT NULL,
    registration_date DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE categories(
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50) UNIQUE
);

CREATE TABLE products(
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category_id INT,
    price DECIMAL(10,2) CHECK(price > 0),
    stock_quantity INT DEFAULT 0,
    FOREIGN KEY(category_id) REFERENCES categories(category_id)
);

CREATE TABLE orders(
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE NOT NULL,
    order_status VARCHAR(30) DEFAULT 'Processing',
    FOREIGN KEY(customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items(
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT CHECK(quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY(order_id) REFERENCES orders(order_id),
    FOREIGN KEY(product_id) REFERENCES products(product_id)
);

CREATE TABLE suppliers(
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL
);

CREATE TABLE product_suppliers(
    supplier_id INT,
    product_id INT,
    PRIMARY KEY(supplier_id, product_id),
    FOREIGN KEY(supplier_id) REFERENCES suppliers(supplier_id),
    FOREIGN KEY(product_id) REFERENCES products(product_id)
);

-- =========================
-- INSERTING DATA
-- =========================

INSERT INTO categories VALUES
(1, 'Electronics'),
(2, 'Clothing'),
(3, 'Appliances');

INSERT INTO customers VALUES
(101,'Arun','Kumar','arun@gmail.com','Chennai','2025-01-10'),
(102,'Meena','Raj','meena@gmail.com','Bangalore','2025-02-15'),
(103,'John','David','john@gmail.com','Hyderabad','2025-03-20'),
(104,'Sita','Rao','sita@gmail.com','Mumbai','2025-04-01');

INSERT INTO products VALUES
(201,'Laptop',1,75000,20),
(202,'Mobile',1,30000,50),
(203,'T-shirt',2,1500,100),
(204,'Washing Machine',3,25000,10),
(205,'Headphones',1,2000,40);

INSERT INTO orders VALUES
(301,101,'2025-05-01','Delivered'),
(302,102,'2025-05-03','Processing'),
(303,103,'2025-05-05','Delivered'),
(304,101,'2025-05-07','Cancelled');

INSERT INTO order_items VALUES
(1,301,201,1,75000),
(2,301,205,2,2000),
(3,302,203,3,1500),
(4,303,202,1,30000),
(5,304,204,1,25000);

INSERT INTO suppliers VALUES
(401,'Tech Distributors','Chennai'),
(402,'Fashion Hub','Delhi'),
(403,'Appliance World','Mumbai');

INSERT INTO product_suppliers VALUES
(401,201),
(401,202),
(402,203),
(403,204),
(401,205);

-- =========================
-- BASIC QUERIES
-- =========================

-- Find customers from Chennai
SELECT *
FROM customers
WHERE city = 'Chennai';

-- Display products with price greater than 20000
SELECT *
FROM products
WHERE price > 20000;

-- Show top 3 expensive products
SELECT *
FROM products
ORDER BY price DESC
LIMIT 3;

-- Find unique cities from customers table
SELECT DISTINCT city
FROM customers;

-- Update stock quantity
UPDATE products
SET stock_quantity = 60
WHERE product_id = 202;

-- Find products between 2000 and 50000
SELECT *
FROM products
WHERE price BETWEEN 2000 AND 50000;

-- =========================
-- AGGREGATE FUNCTIONS
-- =========================

-- Find total number of customers
SELECT COUNT(*) AS total_customers
FROM customers;

-- Find average product price
SELECT AVG(price) AS average_price
FROM products;

-- Find maximum product price
SELECT MAX(price) AS maximum_price
FROM products;

-- Find minimum product price
SELECT MIN(price) AS minimum_price
FROM products;

-- Find total revenue generated
SELECT SUM(quantity * unit_price) AS total_revenue
FROM order_items;

-- Find category-wise average product price
SELECT category_id, AVG(price) AS average_price
FROM products
GROUP BY category_id;

-- Find product count per category
SELECT category_id, COUNT(*) AS product_count
FROM products
GROUP BY category_id;

-- Find categories with average price greater than 10000
SELECT category_id, AVG(price) AS average_price
FROM products
GROUP BY category_id
HAVING AVG(price) > 10000;

-- =========================
-- JOINS
-- =========================

-- Show customer names with their orders
SELECT
    first_name,
    last_name,
    order_id
FROM customers
INNER JOIN orders
ON customers.customer_id = orders.customer_id;

-- Show products and categories using inner join
SELECT
    product_name,
    category_name
FROM products
INNER JOIN categories
ON products.category_id = categories.category_id;

-- Show all customers even if they have no orders
SELECT
    first_name,
    order_id
FROM customers
LEFT JOIN orders
ON customers.customer_id = orders.customer_id;

-- Show every customer-product combination
SELECT
    first_name,
    product_name
FROM customers
CROSS JOIN products;

-- Supplier names with products
SELECT
    t2.supplier_name,
    t1.product_name
FROM products AS t1
INNER JOIN (
    SELECT
        supplier_name,
        product_id,
        suppliers.supplier_id
    FROM suppliers
    INNER JOIN product_suppliers
    ON suppliers.supplier_id = product_suppliers.supplier_id
) AS t2
ON t1.product_id = t2.product_id;

-- =========================
-- SUBQUERIES
-- =========================

-- Products priced above average price
SELECT
    product_name
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
);

-- Find customers who placed orders using EXISTS
SELECT
    first_name,
    last_name
FROM customers AS c
WHERE EXISTS (
    SELECT *
    FROM orders o
    WHERE c.customer_id = o.customer_id
);

-- Products with price greater than all clothing products
SELECT *
FROM products AS t1
WHERE t1.price > ALL (
    SELECT p.price
    FROM products p
    INNER JOIN categories c
    ON p.category_id = c.category_id
    WHERE c.category_name = 'Clothing'
);

-- =========================
-- CASE STATEMENT
-- =========================

SELECT
    product_name,
    price,
    CASE
        WHEN price >= 50000 THEN 'Premium'
        WHEN price >= 10000 THEN 'Mid Range'
        ELSE 'Budget'
    END AS product_category
FROM products;

-- =========================
-- VIEW
-- =========================

CREATE VIEW finance_report AS
SELECT
    o.order_id,
    o.order_date,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS total_amount
FROM orders o
INNER JOIN order_items oi
ON o.order_id = oi.order_id
INNER JOIN products p
ON oi.product_id = p.product_id;

SELECT * FROM finance_report;

-- =========================
-- STORED PROCEDURE
-- =========================

DELIMITER //

CREATE PROCEDURE insert_order(
    IN p_order_id INT,
    IN p_customer_id INT,
    IN p_order_date DATE,
    IN p_order_status VARCHAR(30)
)
BEGIN
    INSERT INTO orders(
        order_id,
        customer_id,
        order_date,
        order_status
    )
    VALUES(
        p_order_id,
        p_customer_id,
        p_order_date,
        p_order_status
    );
END //

DELIMITER ;

CALL insert_order(305,104,'2025-05-10','Processing');

-- =========================
-- INDEXES
-- =========================

CREATE INDEX idx_customer_city
ON customers(city);

CREATE INDEX idx_product_price
ON products(price);

CREATE INDEX idx_order_customer
ON orders(customer_id);

-- =========================
-- REPORT QUERIES
-- =========================

-- Top selling products
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold
FROM products p
INNER JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY total_quantity_sold DESC;

-- Customer order summary view
CREATE VIEW customer_order_summary AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name;

SELECT * FROM customer_order_summary;
