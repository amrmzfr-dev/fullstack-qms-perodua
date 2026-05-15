# API Contracts

## 1. Versioning

All endpoints under `/api/v1/`. No breaking changes within v1; additive only. Breaking changes ship as `/api/v2/`.

## 2. Authentication (customer vs staff)

- **Customer mobile endpoints** (`POST /queue/register`, `POST /queue/checkin`, `GET /queue/status/:id`, `POST /bookings`, `GET /bookings/today`, `DELETE /bookings/:id`, `GET /branches`, `GET /branches/:id`, `GET /car-models`) are **anonymous** — no `Authorization` header required.
- **Staff dashboard endpoints** (`GET /queue/active`, `POST /queue/call-next`) require `Authorization: Bearer <token>` (validation TBD).

## 3. Identity

- No `users` table. Bookings and walk-in tickets are tied to an opaque `device_token` stored on the customer device (not PII).
- Queue tickets do not store external user IDs in this schema revision.

## 4. Endpoints — queue

- `POST /api/v1/queue/register` — body `{ "branch_id": "<uuid>", "service_type": "basic"|"major" }` → `201` `{ "ticket": { ... } }` or `409` `{ "code": "capacity_full" }`.
- `POST /api/v1/queue/checkin` — body `{ "booking_id": "<uuid>", "device_token": "<string>" }` → `200` `{ "ticket": { ... } }`.
- `GET /api/v1/queue/status/:ticket_id` → `200` `{ "ticket": { ..., "position": <int> } }` (`position` is ahead-of-you count when status is `waiting`) | `404`.
- `GET /api/v1/queue/active?branch_id=<uuid>` — staff only → `200` `{ "tickets": [ ... ] }`.
- `POST /api/v1/queue/call-next` — staff only — body `{ "branch_id": "<uuid>", "bay_id": "<uuid>" }` → `200` `{ "ticket": { ... } }` | `204` if no waiting ticket.

## 5. Endpoints — bookings (queue-service)

- `POST /api/v1/bookings` — body `{ "branch_id", "car_model_id", "service_type": "basic"|"major", "scheduled_date": "YYYY-MM-DD", "device_token" }` → `201` `{ "booking": { ... } }`.
- `GET /api/v1/bookings/today?device_token=<string>` → `200` `{ "booking": { ... } }` | `404`.
- `DELETE /api/v1/bookings/:id` — body `{ "device_token": "<string>" }` → `204` | `404`.

## 6. Endpoints — branches & car models (branch-service)

- `GET /api/v1/branches` → `200` `{ "branches": [ ... ] }`.
- `GET /api/v1/branches/:id` → `200` `{ "branch": { ... } }` | `404`.
- `GET /api/v1/car-models` → `200` `{ "car_models": [ { "id", "name" } ] }`.

## 7. Notifications

- `POST /api/v1/notifications/send` — body `{ "external_user_id", "ticket_id", "type", "message" }` → `202` (legacy contract; schema may evolve).

## 8. Error shape

`{ "error": "<message>", "code": "<machine_code>" }`
