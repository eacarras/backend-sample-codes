# 1) Backend API – Node.js/TypeScript (Express + Prisma + PostgreSQL)

**What this shows**
- API design with **auth (JWT)**, **validation (zod)**, **error handling**, and **structured logging** (pino).
- Clean layering: `routes/` → `services/` and **centralized error middleware**.
- **Database integration** with Prisma + PostgreSQL and **safe migrations** (expand/contract pattern).
- **Data validation** on inputs/outputs and consistent HTTP errors.
- **Integration tests** with Jest + Supertest.
- Config via `.env`, health/readiness endpoints, and request IDs for traceability.

**Navigate**
- `src/app.ts`, `src/server.ts` – wiring.
- `src/routes/orders.ts` – REST endpoints + validation.
- `src/services/order.service.ts` – business logic + idempotency.
- `src/middleware/*` – auth + error surface.
- `prisma/schema.prisma` – indexes + comments.
- `tests/api/orders.test.ts` – end‑to‑end integration tests.
