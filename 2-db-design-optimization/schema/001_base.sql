-- PostgreSQL runnable schema (tested on PG >= 14)
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS citext;

-- Customers
DROP TABLE IF EXISTS customer CASCADE;
CREATE TABLE customer (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email      citext UNIQUE NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Products
DROP TABLE IF EXISTS product CASCADE;
CREATE TABLE product (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  sku          text UNIQUE NOT NULL,
  name         text NOT NULL,
  price_cents  integer NOT NULL CHECK (price_cents >= 0),
  active       boolean NOT NULL DEFAULT true,
  created_at   timestamptz NOT NULL DEFAULT now(),
  updated_at   timestamptz NOT NULL DEFAULT now()
);

-- Inventory
DROP TABLE IF EXISTS inventory CASCADE;
CREATE TABLE inventory (
  product_id uuid PRIMARY KEY REFERENCES product(id) ON DELETE CASCADE,
  stock      integer NOT NULL CHECK (stock >= 0),
  reserved   integer NOT NULL DEFAULT 0 CHECK (reserved >= 0),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Orders (range partitioned by month)
DROP TABLE IF EXISTS orders CASCADE;
CREATE TABLE orders (
  id               uuid NOT NULL DEFAULT gen_random_uuid(),
  customer_id      uuid NOT NULL REFERENCES customer(id) ON DELETE RESTRICT,
  status           text NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING','PAID','CANCELED','FAILED','SHIPPED')),
  created_at       timestamptz NOT NULL DEFAULT now(),
  total_cents      integer NOT NULL CHECK (total_cents >= 0),
  idempotency_key  text,
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (date_trunc('month', created_at));

-- Example partitions
DROP TABLE IF EXISTS orders_2025_09 CASCADE;
DROP TABLE IF EXISTS orders_2025_10 CASCADE;
CREATE TABLE orders_2025_09 PARTITION OF orders FOR VALUES FROM ('2025-09-01') TO ('2025-10-01');
CREATE TABLE orders_2025_10 PARTITION OF orders FOR VALUES FROM ('2025-10-01') TO ('2025-11-01');

-- Order items
DROP TABLE IF EXISTS order_item CASCADE;
CREATE TABLE order_item (
  order_id    uuid NOT NULL,
  product_id  uuid NOT NULL,
  qty         integer NOT NULL CHECK (qty > 0),
  price_cents integer NOT NULL CHECK (price_cents >= 0),
  PRIMARY KEY (order_id, product_id),
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES product(id) ON DELETE RESTRICT
);

-- Payments
DROP TABLE IF EXISTS payment CASCADE;
CREATE TABLE payment (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id     uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  provider     text NOT NULL,
  status       text NOT NULL CHECK (status IN ('PENDING','AUTHORIZED','CAPTURED','FAILED','REFUNDED')),
  amount_cents integer NOT NULL CHECK (amount_cents >= 0),
  created_at   timestamptz NOT NULL DEFAULT now()
);

-- Indexes (apply to each monthly partition in real systems)
CREATE UNIQUE INDEX IF NOT EXISTS idx_orders_idempotency_unique_2025_09
  ON orders_2025_09 (idempotency_key) WHERE idempotency_key IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_orders_customer_created_2025_09
  ON orders_2025_09 (customer_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_orders_pending_24h_2025_09
  ON orders_2025_09 (created_at DESC)
  WHERE status = 'PENDING' AND created_at >= now() - interval '24 hours';

CREATE INDEX IF NOT EXISTS idx_order_item_cover
  ON order_item (order_id, product_id, qty, price_cents);

CREATE INDEX IF NOT EXISTS idx_payment_order_created
  ON payment (order_id, created_at DESC);

-- Reservation function (keeps latency predictable under contention)
CREATE OR REPLACE FUNCTION reserve_stock(_product uuid, _qty int)
RETURNS boolean LANGUAGE plpgsql AS $$
BEGIN
  UPDATE inventory
     SET reserved = reserved + _qty,
         updated_at = now()
   WHERE product_id = _product
     AND (stock - reserved) >= _qty;
  RETURN FOUND;
END;
$$;

-- Analytics: daily revenue
DROP MATERIALIZED VIEW IF EXISTS mv_daily_revenue;
CREATE MATERIALIZED VIEW mv_daily_revenue AS
SELECT date_trunc('day', o.created_at)::date AS day,
       SUM(o.total_cents) AS revenue_cents
FROM orders_2025_09 o
WHERE o.status IN ('PAID','SHIPPED')
GROUP BY 1;
CREATE INDEX IF NOT EXISTS idx_mv_daily_revenue_day ON mv_daily_revenue(day);
