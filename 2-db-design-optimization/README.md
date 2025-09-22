# 2) Database Design & Optimization — Advanced PostgreSQL Case Study (EN)

**Context:** Orders/Payments/Inventory for an e‑commerce workload (>10k DAU).  
**Objectives:** predictable latency under burst traffic, safe migrations, analytics‑friendly reads, and concurrency safety.

## ERD (simplified)
```mermaid
erDiagram
  CUSTOMER ||--o{ ORDER : places
  ORDER ||--|{ ORDER_ITEM : contains
  PRODUCT ||--o{ ORDER_ITEM : referenced
  ORDER ||--o| PAYMENT : settled_by
```

## Highlights
- **Monthly range partitioning** on `orders` for pruning and predictable scans.
- **Composite & partial indexes** aligned with hot paths.
- **Idempotency** with a partial unique index on `idempotency_key`.
- **Concurrency** pattern using `FOR UPDATE` / reservation function.
- **Expand/contract migrations** with online backfills.
- Ops knobs: **RDS Proxy**, read replicas, and `statement_timeout`.

### Files
- `schema/001_base.sql` – runnable DDL (PG ≥ 14).
- `seeds/seed_small.sql` – small but realistic dataset.
- `queries/realistic_workloads.sql` – prepared statements used by the app.
- `queries/before_after.sql` – EXPLAIN ANALYZE: before/after tuning.
- `queries/explain_plans.md` – annotated, expected plan shapes (why they’re good).
- `run_all.sql` – one‑shot runner (psql).

### How to run
```bash
export DATABASE_URL="postgresql://user:pass@localhost:5432/appdb"
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f run_all.sql
```
