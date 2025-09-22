# Annotated EXPLAIN Plans (expected shapes)

> Plan text may vary by version/config; these are **expected shapes** when the provided indexes exist.

## 1) Customer timeline
```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, status, total_cents, created_at
FROM orders_2025_09
WHERE customer_id = $1
ORDER BY created_at DESC
LIMIT 20;
```
**Expected:**
```
Limit
  ->  Index Scan using idx_orders_customer_created_2025_09 on orders_2025_09
        Index Cond: (customer_id = $1)
        Order By: created_at DESC
```
**Why it’s good:** covers both the filter and order, avoids sort, keeps p95 low.

---

## 2) Pending last 24h
```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*)
FROM orders_2025_09
WHERE status = 'PENDING' AND created_at >= now() - interval '24 hours';
```
**Expected:**
```
Aggregate
  -> Index Only Scan using idx_orders_pending_24h_2025_09 on orders_2025_09
```
**Why it’s good:** prunes to hot subset and uses index‑only scan for the dashboard.

---

## 3) Top products
```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT oi.product_id, SUM(oi.qty) AS units
FROM order_item oi
JOIN orders_2025_09 o ON o.id = oi.order_id
WHERE o.created_at >= now() - interval '30 days'
GROUP BY 1
ORDER BY units DESC LIMIT 10;
```
**Expected (representative):**
```
Limit
  ->  Sort (units DESC)
        ->  HashAggregate
              ->  Nested Loop
                    -> Index Scan on orders_2025_09 o (partition pruned)
                    -> Index Only Scan on order_item oi (covering)
```
