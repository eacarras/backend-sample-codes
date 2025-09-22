-- BEFORE/AFTER TUNING EXAMPLES (representative)

-- 1) Customer timeline
EXPLAIN ANALYZE
SELECT * FROM orders_2025_09
WHERE customer_id = '00000000-0000-0000-0000-000000000000'
ORDER BY created_at DESC LIMIT 20;

EXPLAIN ANALYZE
SELECT id, status, total_cents, created_at
FROM orders_2025_09
WHERE customer_id = '00000000-0000-0000-0000-000000000000'
ORDER BY created_at DESC LIMIT 20;
-- Expect: Index Scan using idx_orders_customer_created_2025_09, sort avoided.

-- 2) Dashboard pending last 24h
EXPLAIN ANALYZE
SELECT count(*) FROM orders_2025_09
WHERE status = 'PENDING' AND created_at >= now() - interval '24 hours';
-- Expect: Index Only Scan using idx_orders_pending_24h_2025_09

-- 3) Top products (covering index helps)
EXPLAIN ANALYZE
SELECT oi.product_id, SUM(oi.qty) AS units
FROM order_item oi
JOIN orders_2025_09 o ON o.id = oi.order_id
WHERE o.created_at >= now() - interval '30 days'
GROUP BY 1
ORDER BY units DESC LIMIT 10;
