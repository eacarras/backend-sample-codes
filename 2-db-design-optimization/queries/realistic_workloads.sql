-- Prepared queries used by the app

PREPARE q_timeline (uuid) AS
  SELECT id, status, total_cents, created_at
  FROM orders_2025_09
  WHERE customer_id = $1
  ORDER BY created_at DESC
  LIMIT 20;

PREPARE q_pending_24h AS
  SELECT count(*) FROM orders_2025_09
  WHERE status = 'PENDING' AND created_at >= now() - interval '24 hours';

PREPARE q_top_products AS
  SELECT oi.product_id, SUM(oi.qty) AS units
  FROM order_item oi
  JOIN orders_2025_09 o ON o.id = oi.order_id
  WHERE o.created_at >= now() - interval '30 days'
  GROUP BY 1
  ORDER BY units DESC LIMIT 10;
