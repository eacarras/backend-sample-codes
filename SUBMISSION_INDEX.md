# Fueled – Technical Samples (Aaron Carrasco)

This package contains **separate, self‑contained submissions** showcasing my approach to backend APIs, database design & optimization, system architecture, automated testing, IaC, and data pipelines.

Each folder has a **README** describing what to look for, design decisions, and trade‑offs.

## Contents
1. `1-backend-api-node/` – Node/TypeScript **REST API** with auth, validation, error handling, Prisma/PostgreSQL, logging, config, and **integration tests** (Jest + Supertest).  
2. `2-db-design-optimization/` – Before/After write‑ups with SQL for **schema design, migrations, indexing, and query tuning**, including RDS Proxy and Prisma expand/contract migrations.  
3. `3-system-architecture-scalability/` – Microservices design with **SQS, Redis caching, idempotency**, **rate‑limiting**, and **SLOs**. Mermaid diagrams included.  
4. `4-automated-testing/` – Test strategy (unit/integration/contract), examples and **GitHub Actions** CI workflow.  
5. `5-iac-terraform/` – Minimal **Terraform** for ECS Fargate service + RDS Postgres, CloudWatch logs, and Secrets Manager.  
6. `6-etl-pipeline-python/` – Python ETL job (S3 → pandas transform → PostgreSQL) with idempotency and logging.
