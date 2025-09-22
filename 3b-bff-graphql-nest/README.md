# 3b) GraphQL BFF (NestJS + Apollo) – Sample

**What to look for**
- Schema‑first mindset with **code‑first** NestJS decorators.
- **DataLoader** to avoid N+1 on `Order.customerEmail`.
- Input validation (DTOs), error mapping, and clean modules.
- Easy to extend for auth/rate‑limit/OTel.

## Run (optional)
```bash
npm ci
npm run start:dev
# browse http://localhost:3000/graphql
```
