-- Бизнес-анализ. Дата отчёта зафиксирована: 2026-12-01.
-- Выручка = доставленные заказы минус одобренные возвраты.

-- Q1. RFM-сегментация: сводка по группам
WITH refunds AS (
    SELECT order_id, SUM(refund_amount) AS refund FROM returns GROUP BY order_id
), base AS (
    SELECT o.customer_id,
           DATE '2026-12-01' - MAX(o.order_date)           AS recency,
           COUNT(*)                                        AS frequency,
           SUM(o.total_amount - COALESCE(r.refund, 0))     AS monetary
    FROM orders o
    LEFT JOIN refunds r ON r.order_id = o.order_id
    WHERE o.status = 'delivered'
    GROUP BY o.customer_id
), scored AS (
    SELECT *,
           CASE WHEN recency <= 45 THEN 5 WHEN recency <= 90 THEN 4
                WHEN recency <= 180 THEN 3 WHEN recency <= 365 THEN 2 ELSE 1 END AS r,
           CASE WHEN frequency >= 8 THEN 5 WHEN frequency >= 5 THEN 4
                WHEN frequency >= 3 THEN 3 WHEN frequency = 2 THEN 2 ELSE 1 END  AS f,
           NTILE(5) OVER (ORDER BY monetary, customer_id)                        AS m
    FROM base
), labeled AS (
    SELECT *,
           CASE WHEN r >= 4 AND f >= 4 THEN 'Чемпионы'
                WHEN r >= 3 AND f >= 3 THEN 'Лояльные'
                WHEN r >= 4            THEN 'Новые и перспективные'
                WHEN r = 3             THEN 'Требуют внимания'
                WHEN f >= 3            THEN 'В зоне риска'
                ELSE 'Спящие' END AS rfm_segment
    FROM scored
)
SELECT rfm_segment,
       COUNT(*)                  AS customers_cnt,
       ROUND(AVG(recency))       AS avg_recency_days,
       ROUND(AVG(frequency), 1)  AS avg_orders,
       SUM(monetary)             AS revenue,
       ROUND(SUM(monetary) * 100.0 / SUM(SUM(monetary)) OVER (), 1) AS revenue_share_pct
FROM labeled
GROUP BY rfm_segment
ORDER BY revenue DESC;

-- Q2. VIP-клиенты: топ-20 по чистой выручке
WITH refunds AS (
    SELECT order_id, SUM(refund_amount) AS refund FROM returns GROUP BY order_id
)
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name          AS customer,
       s.source_name,
       COUNT(*)                                    AS orders_cnt,
       SUM(o.total_amount - COALESCE(r.refund, 0)) AS net_revenue,
       MAX(o.order_date)                           AS last_order
FROM orders o
JOIN customers c            ON c.customer_id = o.customer_id
JOIN registration_sources s ON s.source_id = c.source_id
LEFT JOIN refunds r         ON r.order_id = o.order_id
WHERE o.status = 'delivered'
GROUP BY c.customer_id, customer, s.source_name
ORDER BY net_revenue DESC
LIMIT 20;

-- Q3. Концентрация выручки: вклад 10% лучших покупателей
WITH refunds AS (
    SELECT order_id, SUM(refund_amount) AS refund FROM returns GROUP BY order_id
), per_customer AS (
    SELECT o.customer_id, SUM(o.total_amount - COALESCE(r.refund, 0)) AS net
    FROM orders o LEFT JOIN refunds r ON r.order_id = o.order_id
    WHERE o.status = 'delivered'
    GROUP BY o.customer_id
), ranked AS (
    SELECT net, NTILE(10) OVER (ORDER BY net DESC, customer_id) AS decile FROM per_customer
)
SELECT COUNT(*) FILTER (WHERE decile = 1)                              AS top_customers,
       SUM(net) FILTER (WHERE decile = 1)                              AS top_revenue,
       ROUND(SUM(net) FILTER (WHERE decile = 1) * 100.0 / SUM(net), 1) AS top_share_pct
FROM ranked;

-- Q4. Повторные покупки
WITH per_customer AS (
    SELECT customer_id, COUNT(*) AS cnt
    FROM orders WHERE status = 'delivered'
    GROUP BY customer_id
)
SELECT COUNT(*)                          AS buyers,
       COUNT(*) FILTER (WHERE cnt >= 2)  AS repeat_buyers,
       ROUND(COUNT(*) FILTER (WHERE cnt >= 2) * 100.0 / COUNT(*), 1) AS repeat_rate_pct,
       ROUND(SUM(cnt) FILTER (WHERE cnt >= 2) * 100.0 / SUM(cnt), 1) AS repeat_buyers_orders_pct
FROM per_customer;

-- Q5. Сколько дней проходит между покупками
WITH gaps AS (
    SELECT order_date - LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS gap
    FROM orders WHERE status = 'delivered'
)
SELECT COUNT(gap)                                           AS repeat_purchases,
       ROUND(AVG(gap))                                      AS avg_gap_days,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY gap)     AS median_gap_days
FROM gaps;

-- Q6. Эффективность промокодов
WITH refunds AS (
    SELECT order_id, SUM(refund_amount) AS refund FROM returns GROUP BY order_id
), costs AS (
    SELECT oi.order_id, SUM(oi.quantity * p.cost) AS cost
    FROM order_items oi JOIN products p ON p.product_id = oi.product_id
    GROUP BY oi.order_id
)
SELECT COALESCE(cp.coupon_code, 'без промокода')  AS coupon,
       COUNT(*)                                   AS orders_cnt,
       ROUND(AVG(o.total_amount))                 AS avg_check,
       SUM(o.discount_amount)                     AS discount_given,
       SUM(o.total_amount - COALESCE(r.refund,0)) AS net_revenue,
       -- маржа без учёта возвращённой на склад себестоимости (консервативно)
       ROUND(SUM(o.total_amount - COALESCE(r.refund,0) - c.cost) * 100.0
             / SUM(o.total_amount - COALESCE(r.refund,0)), 1) AS margin_pct
FROM orders o
JOIN costs c         ON c.order_id = o.order_id
LEFT JOIN coupons cp ON cp.coupon_id = o.coupon_id
LEFT JOIN refunds r  ON r.order_id = o.order_id
WHERE o.status = 'delivered'
GROUP BY coupon
ORDER BY orders_cnt DESC;

-- Q7. Приветственный промокод: возвращаются ли клиенты после первой покупки
WITH first_order AS (
    SELECT DISTINCT ON (customer_id) customer_id, order_date, coupon_id
    FROM orders WHERE status = 'delivered'
    ORDER BY customer_id, order_date, order_id
), counts AS (
    SELECT customer_id, COUNT(*) AS cnt FROM orders WHERE status = 'delivered' GROUP BY customer_id
)
SELECT CASE WHEN f.coupon_id = 1 THEN 'первая покупка с WELCOME10'
            WHEN f.coupon_id IS NULL THEN 'первая покупка без промокода'
            ELSE 'первая покупка с сезонным кодом' END AS first_purchase,
       COUNT(*) AS customers_cnt,
       ROUND(COUNT(*) FILTER (WHERE c.cnt >= 2) * 100.0 / COUNT(*), 1) AS came_back_pct
FROM first_order f JOIN counts c ON c.customer_id = f.customer_id
GROUP BY 1
ORDER BY customers_cnt DESC;

-- Q8. Customer Lifetime Value по источникам регистрации
--     CLV = чистая валовая прибыль на одного покупателя за всё время
WITH refunds AS (
    SELECT order_id, SUM(refund_amount) AS refund FROM returns GROUP BY order_id
), costs AS (
    SELECT oi.order_id, SUM(oi.quantity * p.cost) AS cost
    FROM order_items oi JOIN products p ON p.product_id = oi.product_id
    GROUP BY oi.order_id
), per_customer AS (
    SELECT o.customer_id,
           COUNT(*) AS cnt,
           SUM(o.total_amount - COALESCE(r.refund,0))          AS revenue,
           SUM(o.total_amount - COALESCE(r.refund,0) - c.cost) AS profit
    FROM orders o
    JOIN costs c        ON c.order_id = o.order_id
    LEFT JOIN refunds r ON r.order_id = o.order_id
    WHERE o.status = 'delivered'
    GROUP BY o.customer_id
)
SELECT COALESCE(s.source_name, 'ВСЕ КЛИЕНТЫ') AS source,
       COUNT(*)                    AS buyers,
       ROUND(AVG(pc.cnt), 1)       AS avg_orders,
       ROUND(AVG(pc.revenue))      AS clv_revenue,
       ROUND(AVG(pc.profit))       AS clv_profit
FROM per_customer pc
JOIN customers cu           ON cu.customer_id = pc.customer_id
JOIN registration_sources s ON s.source_id = cu.source_id
GROUP BY ROLLUP (s.source_name)
ORDER BY GROUPING(s.source_name) DESC, clv_revenue DESC;

-- Q9. Динамика среднего чека по месяцам
SELECT TO_CHAR(order_date, 'YYYY-MM')  AS month,
       COUNT(*)                        AS orders_cnt,
       SUM(total_amount)               AS revenue_before_returns,
       ROUND(AVG(total_amount))        AS avg_check
FROM orders
WHERE status = 'delivered'
GROUP BY month
ORDER BY month;

-- Q10. Churn Rate: покупатели без покупок более 180 дней
WITH last_order AS (
    SELECT customer_id, MAX(order_date) AS last_date
    FROM orders WHERE status = 'delivered'
    GROUP BY customer_id
)
SELECT COUNT(*) AS buyers,
       COUNT(*) FILTER (WHERE DATE '2026-12-01' - last_date > 180) AS churned,
       ROUND(COUNT(*) FILTER (WHERE DATE '2026-12-01' - last_date > 180) * 100.0 / COUNT(*), 1) AS churn_rate_pct
FROM last_order;

-- Q11. Churn по источникам регистрации
WITH last_order AS (
    SELECT customer_id, MAX(order_date) AS last_date
    FROM orders WHERE status = 'delivered'
    GROUP BY customer_id
)
SELECT s.source_name,
       COUNT(*) AS buyers,
       ROUND(COUNT(*) FILTER (WHERE DATE '2026-12-01' - l.last_date > 180) * 100.0 / COUNT(*), 1) AS churn_rate_pct
FROM last_order l
JOIN customers c            ON c.customer_id = l.customer_id
JOIN registration_sources s ON s.source_id = c.source_id
GROUP BY s.source_name
ORDER BY churn_rate_pct;

-- Q12. Самые прибыльные клиентские сегменты
WITH refunds AS (
    SELECT order_id, SUM(refund_amount) AS refund FROM returns GROUP BY order_id
)
SELECT s.segment_name,
       COUNT(DISTINCT c.customer_id)               AS customers_cnt,
       COUNT(o.order_id)                           AS orders_cnt,
       COALESCE(SUM(o.total_amount - COALESCE(r.refund,0)), 0) AS net_revenue,
       ROUND(COALESCE(SUM(o.total_amount - COALESCE(r.refund,0)), 0) * 100.0
             / SUM(SUM(o.total_amount - COALESCE(r.refund,0))) OVER (), 1) AS share_pct
FROM customer_segments s
JOIN customers c    ON c.segment_id = s.segment_id
LEFT JOIN orders o  ON o.customer_id = c.customer_id AND o.status = 'delivered'
LEFT JOIN refunds r ON r.order_id = o.order_id
GROUP BY s.segment_id, s.segment_name
ORDER BY net_revenue DESC;

-- Q13. Категории: выручка и валовая прибыль (с учётом скидок, до возвратов)
SELECT cat.category_name,
       SUM(oi.quantity) AS units,
       ROUND(SUM(oi.quantity * oi.unit_price * o.total_amount / o.subtotal_amount)) AS revenue,
       ROUND(SUM(oi.quantity * (oi.unit_price * o.total_amount / o.subtotal_amount - p.cost))) AS gross_profit
FROM order_items oi
JOIN orders o       ON o.order_id = oi.order_id AND o.status = 'delivered'
JOIN products p     ON p.product_id = oi.product_id
JOIN categories cat ON cat.category_id = p.category_id
GROUP BY cat.category_name
ORDER BY revenue DESC;

-- Q14. Воронка активности клиентов
SELECT activity_type,
       COUNT(*)                    AS events,
       COUNT(DISTINCT customer_id) AS customers_cnt
FROM customer_activity
GROUP BY activity_type
ORDER BY events DESC;
