-- Фильтрация: WHERE, BETWEEN, IN, LIKE, IS NULL

-- Q1. Крупные заказы (от 700 000 тг) за 2026 год
SELECT order_id, customer_id, order_date, total_amount
FROM orders
WHERE total_amount >= 700000
  AND order_date BETWEEN '2026-01-01' AND '2026-12-31'
ORDER BY total_amount DESC
LIMIT 20;

-- Q2. Клиенты из социальных сетей, зарегистрированные в 2026 году
SELECT customer_id, first_name, last_name, source_id, registration_date
FROM customers
WHERE source_id IN (2, 3) AND registration_date >= '2026-01-01'
ORDER BY registration_date DESC
LIMIT 20;

-- Q3. Товары Apple и Samsung дешевле 200 000 тг
SELECT product_name, brand, price
FROM products
WHERE brand IN ('Apple', 'Samsung') AND price < 200000
ORDER BY brand, price;

-- Q4. Поиск товаров по части названия
SELECT product_name, price
FROM products
WHERE product_name ILIKE '%galaxy%'
ORDER BY price DESC;

-- Q5. Заказы без промокода, которые ещё не доставлены
SELECT order_id, order_date, status, total_amount
FROM orders
WHERE coupon_id IS NULL AND status IN ('processing', 'shipped')
ORDER BY order_date DESC;

-- Q6. Отрицательные отзывы с комментарием
SELECT review_id, product_id, rating, comment_text, review_date
FROM reviews
WHERE rating <= 2 AND comment_text IS NOT NULL
ORDER BY review_date DESC
LIMIT 15;
