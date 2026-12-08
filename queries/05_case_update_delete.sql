-- CASE, UPDATE, DELETE
-- Все изменения выполняются в транзакции и в конце отменяются (ROLLBACK),
-- чтобы не искажать аналитику. Для сохранения замените ROLLBACK на COMMIT.

BEGIN;

-- 1. CASE: размер чека
SELECT CASE
         WHEN total_amount < 50000  THEN '1. до 50 тыс'
         WHEN total_amount < 200000 THEN '2. 50-200 тыс'
         WHEN total_amount < 500000 THEN '3. 200-500 тыс'
         ELSE '4. от 500 тыс'
       END AS check_group,
       COUNT(*) AS orders_cnt,
       SUM(total_amount) AS amount
FROM orders
WHERE status = 'delivered'
GROUP BY 1
ORDER BY 1;

-- 2. UPDATE + CASE: пересчёт сегмента клиента по чистой сумме покупок
UPDATE customers c
SET segment_id = CASE
        WHEN t.net >= 2000000 THEN 4
        WHEN t.net >= 700000  THEN 3
        WHEN t.net >= 150000  THEN 2
        ELSE 1
    END
FROM (
    SELECT cu.customer_id,
           COALESCE(SUM(o.total_amount - COALESCE(r.refund, 0)), 0) AS net
    FROM customers cu
    LEFT JOIN orders o ON o.customer_id = cu.customer_id AND o.status = 'delivered'
    LEFT JOIN (SELECT order_id, SUM(refund_amount) AS refund
               FROM returns GROUP BY order_id) r ON r.order_id = o.order_id
    GROUP BY cu.customer_id
) t
WHERE t.customer_id = c.customer_id;

SELECT s.segment_name, COUNT(*) AS customers_cnt
FROM customers c
JOIN customer_segments s ON s.segment_id = c.segment_id
GROUP BY s.segment_id, s.segment_name
ORDER BY s.segment_id;

-- 3. UPDATE: повышение цен на аксессуары на 5%
UPDATE products
SET price = ROUND(price * 1.05, -1)
WHERE category_id = 8;

SELECT product_name, price FROM products WHERE category_id = 8 ORDER BY price DESC;

-- 4. UPDATE: отключить товары без единой продажи
UPDATE products p
SET is_active = FALSE
WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.product_id = p.product_id);

-- 5. DELETE: старые события просмотра (раньше 2025-07-01)
DELETE FROM customer_activity
WHERE activity_type = 'view' AND activity_date < '2025-07-01';

-- 6. DELETE: отменённые заказы 2025 года
--    (позиции и платежи удаляются каскадно)
DELETE FROM orders
WHERE status = 'cancelled' AND order_date < '2026-01-01';

SELECT status, COUNT(*) AS orders_left FROM orders GROUP BY status ORDER BY status;

ROLLBACK;
