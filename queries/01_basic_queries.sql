-- Базовые запросы: SELECT, ORDER BY, LIMIT, DISTINCT

-- Q1. Первые 10 клиентов
SELECT customer_id, first_name, last_name, email, registration_date
FROM customers
ORDER BY customer_id
LIMIT 10;

-- Q2. Каталог товаров: самые дорогие позиции
SELECT product_name, brand, price
FROM products
ORDER BY price DESC
LIMIT 10;

-- Q3. Города доставки
SELECT DISTINCT city
FROM customer_addresses
ORDER BY city;

-- Q4. Наценка по товарам
SELECT product_name, price, cost,
       price - cost AS margin,
       ROUND((price - cost) / price * 100, 1) AS margin_pct
FROM products
ORDER BY margin_pct DESC
LIMIT 10;

-- Q5. Последние 10 заказов
SELECT order_id, customer_id, order_date, status, total_amount
FROM orders
ORDER BY order_date DESC, order_id DESC
LIMIT 10;
