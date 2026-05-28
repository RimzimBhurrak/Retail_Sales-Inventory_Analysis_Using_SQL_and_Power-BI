CREATE DATABASE retail_analysis;
USE retail_analysis;
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(255),
    brand_id INT,
    category_id INT,
    model_year VARCHAR(20),
    list_price DECIMAL(10,2),
    price_category VARCHAR(50)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_status INT,
    status_name VARCHAR(50),
    order_date DATE,
    required_date DATE,
    shipped_date DATE NULL,
    delivery_delay VARCHAR(50),
    date_check VARCHAR(50),
    required_date_check VARCHAR(50),
    shipment_status VARCHAR(50),
    store_id INT,
    staff_id INT
);

CREATE TABLE order_items (
    order_id INT,
    item_id INT,
    product_id INT,
    quantity INT,
    list_price DECIMAL(10,2),
    discount DECIMAL(4,2),
    sales_amount DECIMAL(10,2)
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(255),
    street VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(50),
    zip_code VARCHAR(20)
);

CREATE TABLE stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(255),
    phone VARCHAR(20),
    email VARCHAR(255),
    street VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(50),
    zip_code VARCHAR(20)
);

CREATE TABLE staffs (
    staff_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(255),
    phone VARCHAR(20),
    active INT,
    store_id INT,
    manager_id INT NULL,
    manager_check VARCHAR(50)
);

CREATE TABLE brands (
    brand_id INT PRIMARY KEY,
    brand_name VARCHAR(255)
);
CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(255)
);

CREATE TABLE stocks (
    store_id INT,
    product_id INT,
    quantity INT,
    stock_check VARCHAR(50)
);
Describe staffs;
SHOW TABLES;
SELECT COUNT(*) FROM orders;
DESCRIBE customers;
DESCRIBE orders;

ALTER TABLE orders
ADD CONSTRAINT fk_customer
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id);

ALTER TABLE orders
ADD CONSTRAINT fk_store
FOREIGN KEY (store_id)
REFERENCES stores(store_id);

ALTER TABLE orders
ADD CONSTRAINT fk_staff
FOREIGN KEY (staff_id)
REFERENCES staffs(staff_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_order
FOREIGN KEY (order_id)
REFERENCES orders(order_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_product
FOREIGN KEY (product_id)
REFERENCES products(product_id);

ALTER TABLE products
ADD CONSTRAINT fk_brand
FOREIGN KEY (brand_id)
REFERENCES brands(brand_id);

ALTER TABLE products
ADD CONSTRAINT fk_category
FOREIGN KEY (category_id)
REFERENCES categories(category_id);

ALTER TABLE stocks
ADD CONSTRAINT fk_stock_store
FOREIGN KEY (store_id)
REFERENCES stores(store_id);

ALTER TABLE stocks
ADD CONSTRAINT fk_stock_product
FOREIGN KEY (product_id)
REFERENCES products(product_id);

SHOW CREATE TABLE orders;

SELECT 
SUM(quantity * list_price * (1-discount)) AS total_sales
FROM order_items;

SELECT 
p.product_name,
SUM(oi.quantity) AS total_quantity_sold
FROM order_items oi
JOIN products p
ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_quantity_sold DESC
LIMIT 10;

SELECT 
s.store_name,
SUM(oi.quantity * oi.list_price * (1-oi.discount)) AS total_sales
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
JOIN stores s
ON o.store_id = s.store_id
GROUP BY s.store_name
ORDER BY total_sales DESC;

SELECT 
customer_id,
COUNT(order_id) AS total_orders
FROM orders
GROUP BY customer_id
HAVING COUNT(order_id) > 1
ORDER BY total_orders DESC;

SELECT 
c.first_name,
c.last_name,
SUM(oi.quantity * oi.list_price * (1-oi.discount)) AS total_spent
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY c.customer_id
ORDER BY total_spent DESC
LIMIT 10;

SELECT 
p.product_name,
s.quantity
FROM stocks s
JOIN products p
ON s.product_id = p.product_id
WHERE s.quantity < 10
ORDER BY s.quantity ASC;

SELECT 
p.product_name
FROM stocks s
JOIN products p
ON s.product_id = p.product_id
WHERE s.quantity = 0;

SELECT 
status_name,
COUNT(*) AS total_orders
FROM orders
GROUP BY status_name;

SELECT 
shipment_status,
COUNT(*) AS total_orders
FROM orders
GROUP BY shipment_status;

SELECT 
s.full_name,
COUNT(o.order_id) AS total_orders_handled
FROM staffs s
JOIN orders o
ON s.staff_id = o.staff_id
GROUP BY s.staff_id
ORDER BY total_orders_handled DESC;

CREATE VIEW sales_summary AS
SELECT 
p.product_name,
SUM(oi.quantity) AS total_quantity,
SUM(oi.quantity * oi.list_price * (1-oi.discount)) AS total_sales
FROM order_items oi
JOIN products p
ON oi.product_id = p.product_id
GROUP BY p.product_name;

SELECT * FROM sales_summary;

CREATE VIEW customer_sales AS
SELECT 
c.customer_id,
c.first_name,
c.last_name,
SUM(oi.quantity * oi.list_price * (1-oi.discount)) AS total_spent
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY c.customer_id;

CREATE VIEW store_sales AS
SELECT 
s.store_name,
SUM(oi.quantity * oi.list_price * (1-oi.discount)) AS total_sales
FROM stores s
JOIN orders o
ON s.store_id = o.store_id
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY s.store_name;

