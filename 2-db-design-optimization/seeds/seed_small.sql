-- Seed data for demo
TRUNCATE customer, product, inventory, orders_2025_09, orders_2025_10, order_item, payment RESTART IDENTITY CASCADE;

INSERT INTO customer (email) VALUES
  ('alice@example.com'),
  ('bob@example.com');

INSERT INTO product (sku, name, price_cents) VALUES
  ('SKU-RED-TSHIRT',  'Red T-Shirt',   1999),
  ('SKU-BLUE-MUG',    'Blue Mug',       999),
  ('SKU-GREEN-CAP',   'Green Cap',     1499);

INSERT INTO inventory (product_id, stock, reserved, updated_at)
SELECT id, 500, 0, now() FROM product;

WITH c AS (SELECT id FROM customer WHERE email='alice@example.com')
INSERT INTO orders_2025_09 (id, customer_id, status, created_at, total_cents, idempotency_key)
VALUES
  (gen_random_uuid(), (SELECT id FROM c), 'PAID',    '2025-09-05T11:00Z', 1999+999, 'idem-1'),
  (gen_random_uuid(), (SELECT id FROM c), 'PENDING', '2025-09-15T15:00Z', 1499,     NULL);

WITH o AS (SELECT id FROM orders_2025_09 ORDER BY created_at ASC LIMIT 1),
pr AS (SELECT id, price_cents FROM product WHERE sku IN ('SKU-RED-TSHIRT','SKU-BLUE-MUG'))
INSERT INTO order_item (order_id, product_id, qty, price_cents)
SELECT (SELECT id FROM o), id, 1, price_cents FROM pr;

INSERT INTO payment (order_id, provider, status, amount_cents, created_at)
SELECT o.id, 'stripe', 'CAPTURED', o.total_cents, o.created_at + interval '5 minutes'
FROM orders_2025_09 o WHERE o.status='PAID';
