# 3) System Architecture & Scalability

**Scenario:** multi‑surface e‑commerce (web/mobile) with 3rd‑party providers.  
**Goals:** low latency, reliability, and team autonomy.

## Key decisions
- **GraphQL BFF (schema‑first)** for client contracts; REST for internal services.
- **Async** with **SQS** (enqueue webhooks/emails/integrations), **DLQ** and retries w/ backoff.
- **Idempotency** keys on mutating endpoints; **rate‑limiting** at the gateway.
- **Caching**: Redis (sessions/tokens/results) + GraphQL **dataloaders** to avoid N+1.
- **Observability**: OpenTelemetry traces/metrics/logs; dashboard per domain and **SLOs** (P95 latency + error rate).
- **Security**: JWT/OAuth, least‑privilege IAM, secrets in **AWS Secrets Manager**.

## Component Diagram
```mermaid
flowchart LR
  Client[Web/Mobile] --> GW[API Gateway / WAF<br/>rate-limit + authz]
  GW --> BFF[GraphQL BFF (NestJS/Apollo)]
  BFF --> ORD[Orders Service]
  BFF --> CAT[Catalog Service]
  BFF --> REDIS[(Redis cache)]
  ORD --> PG[(PostgreSQL - Orders)]
  CAT --> PG2[(PostgreSQL - Catalog)]
  ORD --> Q[SQS queue]
  Worker[Async Worker (Lambda/ECS)] --> Q
  Worker --> Mail[(Email/Webhook Provider)]
  subgraph Observability
    OTel[OpenTelemetry]
    CW[CloudWatch/Grafana]
  end
  BFF -. traces .-> OTel
  ORD -. metrics/logs .-> OTel
  OTel --> CW
```

## Request Lifecycle (Create Order)
```mermaid
sequenceDiagram
  autonumber
  participant C as Client (web/mobile)
  participant G as API Gateway (rate-limit/WAF)
  participant B as GraphQL BFF
  participant O as Orders Service
  participant Q as SQS
  participant W as Worker
  C->>G: HTTP POST mutation {Idempotency-Key}
  G->>B: forward (validated JWT)
  B->>O: POST /orders (validated)
  O-->>B: 201 Created {orderId}
  O->>Q: enqueue "order.created"
  B-->>C: {orderId}
  W->>Q: consume (retry w/ backoff; DLQ on max)
  W->>Mail: send receipt / webhook
```

## Failure & Resiliency
```mermaid
flowchart TD
  A[Client] -->|burst| G[API GW: token bucket]
  G --> S[Service]
  S -->|timeout| CB{Circuit Breaker}
  CB -->|open| Cache[(Cached response)]
  S -->|429/503| A2[Graceful degrade + retry header]
  S --> Q[SQS] --> W[Worker] --> DLQ[Dead Letter Queue]
```
