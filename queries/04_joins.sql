-- Соединения таблиц: INNER, LEFT, несколько JOIN

-- Q1. Заказы с именами клиентов и городом доставки
SELECT o.order_id, o.order_date, c.first_name, c.last_name, a.city, o.total_amount
FROM orders o
JOIN customers c          ON c.customer_id = o.customer_id
JOIN customer_addresses a ON a.address_id  = o.address_id
ORDER BY o.order_date DESC, o.order_id DESC
LIMIT 15;

-- Q2. Продажи по категориям
SELECT cat.category_name,
       SUM(oi.quantity)                 AS units,
       SUM(oi.quantity * oi.unit_price) AS gross_sales
FROM order_items oi
JOIN orders o       ON o.order_id = oi.order_id AND o.status = 'delivered'
JOIN products p     ON p.product_id = oi.product_id
JOIN categories cat ON cat.category_id = p.category_id
GROUP BY cat.category_name
ORDER BY gross_sales DESC;

-- Q3. Товары, которые ни разу не покупали (LEFT JOIN)
SELECT p.product_id, p.product_name, p.price
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
WHERE oi.order_item_id IS NULL;

-- Q4. Зарегистрированные клиенты без заказов
SELECT c.customer_id, c.first_name, c.last_name, c.registration_date, s.source_name
FROM customers c
JOIN registration_sources s ON s.source_id = c.source_id
LEFT JOIN orders o          ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.registration_date DESC
LIMIT 20;

-- Q5. Состав возвратов
SELECT r.return_id, r.return_date, p.product_name, ri.quantity, r.reason, r.status, r.refund_amount
FROM returns r
JOIN return_items ri ON ri.return_id = r.return_id
JOIN order_items oi  ON oi.order_item_id = ri.order_item_id
JOIN products p      ON p.product_id = oi.product_id
ORDER BY r.return_date DESC
LIMIT 15;

-- Q6. Использованные промокоды и их условия
SELECT cp.coupon_code, d.discount_name, d.discount_type, d.discount_value,
       COUNT(o.order_id) AS times_used
FROM coupons cp
JOIN discounts d    ON d.discount_id = cp.discount_id
LEFT JOIN orders o  ON o.coupon_id = cp.coupon_id AND o.status <> 'cancelled'
GROUP BY cp.coupon_code, d.discount_name, d.discount_type, d.discount_value
ORDER BY times_used DESC;
