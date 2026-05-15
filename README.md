# Perodua QMS

Perodua QMS is a multi-branch vehicle service queue management platform for Perodua service centres across Malaysia. It provides backend APIs consumed by Perodua's P Circle mobile app and includes two web frontends for operational staff and administrators.

## Architecture overview

The platform is built with four Go microservices behind NGINX, two web applications for staff and admin use, and shared PostgreSQL and Redis infrastructure.

## Folder structure

```
perodua-qms/
├── .github/workflows/        # queue-service.yml, staff-dashboard.yml, admin-portal.yml
├── apps/
│   ├── staff-dashboard/      # React + Vite + TS
│   └── admin-portal/         # Next.js 15 + TS
├── services/
│   ├── queue-service/        # Go/Gin :8081
│   ├── notification-service/ # Go/Gin :8082
│   ├── branch-service/       # Go/Gin :8083
│   └── analytics-service/    # Go/Gin :8084
├── infra/
│   ├── docker-compose.yml
│   ├── docker-compose.dev.yml
│   ├── nginx/nginx.conf
│   └── postgres/init.sql
├── docs/                     # architecture.md, api-contracts.md
├── .gitignore
├── .env.example
└── README.md
```

## Tech stack

| Layer | Tech |
|---|---|
| Frontend Staff | React + TypeScript + Vite |
| Frontend Admin | Next.js 15 + TypeScript |
| Backend | Go 1.23 + Gin |
| DB | PostgreSQL 16 |
| Cache | Redis 7 |
| Proxy | NGINX |

## Local development

- `docker compose -f infra/docker-compose.yml up`
- `cd apps/staff-dashboard && npm install && npm run dev`
- `cd apps/admin-portal && npm install && npm run dev`
- per Go service: `cd services/<name> && go mod tidy && go run ./cmd`

## P Circle Integration Notes

- This backend is consumed by the **P Circle mobile app** (Perodua's customer app).
- Mobile feature delivery is owned by the P Circle team — no Flutter/Dart code in this repo.
- All endpoints require `Authorization: Bearer <p_circle_token>`. Token validation spec TBD.
- API versioning policy: **no breaking changes within v1**. Additive changes only. Breaking changes → `/api/v2/`.
- Identity: queue service stores `external_user_id` (P Circle UUID) — never PII.

## License / Status

Internal project, work in progress.
