USE Bikes_Customers;
SHOW TABLES;
-- view customers
SELECT * FROM customers;
-- count customers
SELECT COUNT(*) AS total_customers
FROM customers;
-- customers by city 

SELECT city, COUNT(*) AS customers
FROM customers
GROUP BY city
ORDER BY customers DESC;

-- view products
SELECT * FROM products;

-- average product price
SELECT AVG(list_price) AS avg_price
FROM products;

-- products by model year
SELECT model_year, COUNT(*) AS products
FROM products
GROUP BY model_year;

-- orders overview 
SELECT * FROM orders;

-- orders by status 
SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status;

-- orders per store 
SELECT store_id, COUNT(*) AS orders
FROM orders
GROUP BY store_id;

-- stock levels 
SELECT * FROM stocks;

-- Orders with customers names
SELECT o.order_id, c.first_name, c.last_name, o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- Orders with store names

SELECT o.order_id, s.store_name, o.order_date
FROM orders o
JOIN stores s ON o.store_id = s.store_id;

-- Orders with staff names 
SELECT o.order_id, st.first_name, st.last_name
FROM orders o
JOIN staffs st ON o.staff_id = st.staff_id;

-- view order items
SELECT * FROM order_items;

-- Revenue per order item

SELECT order_id,
       quantity,
       list_price,
       discount,
       quantity * list_price * (1 - discount) AS revenue
FROM order_items;

-- Total revenue

SELECT SUM(quantity * list_price * (1 - discount)) AS total_revenue
FROM order_items;

-- Revenue per order
SELECT order_id,
       SUM(quantity * list_price * (1 - discount)) AS order_revenue
FROM order_items
GROUP BY order_id;

-- Order items + products
SELECT oi.order_id, p.product_name, oi.quantity
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id;

-- Revenue per product
SELECT p.product_name,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY revenue DESC;

-- Top 10 products
SELECT p.product_name,
       SUM(oi.quantity) AS units_sold
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY units_sold DESC
LIMIT 10;

-- Products per brand 
SELECT b.brand_name, COUNT(*) AS products
FROM products p
JOIN brands b ON p.brand_id = b.brand_id
GROUP BY b.brand_name;

-- Revenue per brand 
SELECT b.brand_name,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN brands b ON p.brand_id = b.brand_id
GROUP BY b.brand_name
ORDER BY revenue DESC;

-- Revenue per category 

SELECT c.category_name,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.category_name;

-- Orders per customer 
SELECT c.customer_id, c.first_name, COUNT(o.order_id) AS orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name;

-- Revenue per customer 
SELECT c.first_name, c.last_name,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.first_name, c.last_name
ORDER BY revenue DESC;

-- Top 5 customers 
SELECT c.first_name, c.last_name,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.first_name, c.last_name
ORDER BY revenue DESC
LIMIT 5;

-- Revenue per store
SELECT s.store_name,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS revenue
FROM stores s
JOIN orders o ON s.store_id = o.store_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY s.store_name;

-- Orders per store 
SELECT s.store_name, COUNT(o.order_id) AS orders
FROM stores s
JOIN orders o ON s.store_id = o.store_id
GROUP BY s.store_name;

-- Orders per staff

SELECT st.first_name, st.last_name, COUNT(o.order_id) AS orders
FROM staffs st
JOIN orders o ON st.staff_id = o.staff_id
GROUP BY st.first_name, st.last_name;

-- Revenue per staff

SELECT st.first_name, st.last_name,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS revenue
FROM staffs st
JOIN orders o ON st.staff_id = o.staff_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY st.first_name, st.last_name;

-- stock per product per store

SELECT s.store_name, p.product_name, st.quantity
FROM stocks st
JOIN stores s ON st.store_id = s.store_id
JOIN products p ON st.product_id = p.product_id;

-- Low stock products
SELECT p.product_name, st.quantity
FROM stocks st
JOIN products p ON st.product_id = p.product_id
WHERE st.quantity < 10;

-- Products never sold

SELECT p.product_name
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

-- orders by month 
SELECT MONTH(order_date) AS month, COUNT(*) AS orders
FROM orders
GROUP BY MONTH(order_date);

-- Revenue by month 
SELECT MONTH(o.order_date) AS month,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY MONTH(o.order_date);

-- Average order value 
SELECT AVG(order_revenue) AS avg_order_value
FROM (
  SELECT order_id,
         SUM(quantity * list_price * (1 - discount)) AS order_revenue
  FROM order_items
  GROUP BY order_id
) t;

-- Best selling category per store
SELECT s.store_name, c.category_name,
       SUM(oi.quantity) AS units_sold
FROM stores s
JOIN orders o ON s.store_id = o.store_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY s.store_name, c.category_name;

-- Discount impact

SELECT discount,
       SUM(quantity * list_price * (1 - discount)) AS revenue
FROM order_items
GROUP BY discount;

-- Repeat customers 

SELECT customer_id, COUNT(order_id) AS orders
FROM orders
GROUP BY customer_id
HAVING COUNT(order_id) > 1;

-- Customer lifetime value (basic)

SELECT c.customer_id,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS lifetime_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id;

-- Inventory Risk (low stock)

SELECT s.store_name,
       p.product_name,
       st.quantity
FROM stocks st
JOIN stores s ON st.store_id = s.store_id
JOIN products p ON st.product_id = p.product_id
WHERE st.quantity < 10
ORDER BY st.quantity;

-- Discount Effect on Revenue
SELECT discount,
       COUNT(*) AS items_sold,
       SUM(quantity * list_price * (1 - discount)) AS revenue
FROM order_items
GROUP BY discount
ORDER BY discount;

-- 


















































