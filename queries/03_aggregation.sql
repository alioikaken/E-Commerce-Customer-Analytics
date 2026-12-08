-- Агрегация: COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING

-- Q1. Общие показатели по доставленным заказам
SELECT COUNT(*)                        AS orders_cnt,
       COUNT(DISTINCT customer_id)     AS buyers,
       SUM(total_amount)               AS revenue,
       ROUND(AVG(total_amount))        AS avg_check,
       MIN(total_amount)               AS min_check,
       MAX(total_amount)               AS max_check
FROM orders
WHERE status = 'delivered';

-- Q2. Заказы по статусам
SELECT status, COUNT(*) AS orders_cnt, SUM(total_amount) AS amount
FROM orders
GROUP BY status
ORDER BY orders_cnt DESC;

-- Q3. Способы оплаты
SELECT payment_method, COUNT(*) AS payments_cnt, SUM(amount) AS amount
FROM payments
WHERE status = 'paid'
GROUP BY payment_method
ORDER BY amount DESC;

-- Q4. Клиенты с 8 и более заказами
SELECT customer_id, COUNT(*) AS orders_cnt, SUM(total_amount) AS amount
FROM orders
WHERE status = 'delivered'
GROUP BY customer_id
HAVING COUNT(*) >= 8
ORDER BY orders_cnt DESC, amount DESC;

-- Q5. Рейтинг товаров (не менее 10 отзывов)
SELECT product_id, COUNT(*) AS reviews_cnt, ROUND(AVG(rating), 2) AS avg_rating
FROM reviews
GROUP BY product_id
HAVING COUNT(*) >= 10
ORDER BY avg_rating DESC
LIMIT 10;

-- Q6. Причины возвратов
SELECT reason, COUNT(*) AS returns_cnt, SUM(refund_amount) AS refunded
FROM returns
GROUP BY reason
ORDER BY returns_cnt DESC;
