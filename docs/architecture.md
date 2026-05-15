# Architecture

Services
- queue-service:        :8081  /api/v1/queue
- notification-service: :8082  /api/v1/notifications
- branch-service:       :8083  /api/v1/branches
- analytics-service:    :8084  /api/v1/analytics

All services sit behind NGINX on port 80.
PostgreSQL on 5432. Redis on 6379.

Frontends
- Staff dashboard: React + TypeScript + Vite (dev :5173)
- Admin portal:    Next.js 15 + TypeScript (dev :3000)
- Customer mobile: P Circle app (external — not in this repo)

Auth
- All requests carry Authorization: Bearer <p_circle_token>.
- Identity (user accounts, profile, PII) is owned by P Circle.
- This backend persists only external_user_id (VARCHAR(128)).
