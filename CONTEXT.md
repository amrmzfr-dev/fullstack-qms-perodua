# Perodua QMS — Project Context

## Project
Perodua QMS — multi-branch vehicle service queue management for Perodua service centres in Malaysia. Production customer traffic is expected via the **P Circle** app; this repo includes a **Flutter prototype** under `apps/mobile/` for booking, centre queue number, and ticket status UX. Staff dashboard (React) and admin portal (Next.js) remain in `apps/`.

## Current Task
_No active task._

## Active Branch / PR
main (initial scaffold)

---

## Stack (LOCKED)
| Layer | Tech |
|---|---|
| Staff dashboard | React + TypeScript (Vite) |
| Admin portal | Next.js 15 + TypeScript |
| Backend services | Go 1.23 + Gin |
| Database | PostgreSQL 16 |
| Cache | Redis 7 |
| Reverse proxy | NGINX |
| Auth | P Circle (external) — Bearer token, validation TBD |
| Module prefix | `github.com/neroki/perodua-qms/services/<name>` |

## Structure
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
NOTE: `apps/mobile/` is intentionally omitted — P Circle owns mobile. (An internal Flutter prototype may exist under `apps/mobile/` for UX experiments; it is not part of the locked structure tree.)

---

## Plan (Cursor: execute this)

### Foreman Bay Job Management — job-service + bay-manager Tauri app

**Key constraint:** Foreman = technician. Single role. The person at the bay claims their own jobs and updates their own status. No assignment-to-others flow, no mode selector.

---

#### 1. Schema — append to `infra/postgres/init.sql`

```sql
CREATE TABLE technicians (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_id UUID NOT NULL REFERENCES branches(id),
  name TEXT NOT NULL,
  employee_id TEXT UNIQUE NOT NULL,
  is_active BOOLEAN DEFAULT true
);

CREATE TABLE bays (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_id UUID NOT NULL REFERENCES branches(id),
  bay_number INT NOT NULL,
  label TEXT NOT NULL,       -- e.g. "Bay 1"
  is_active BOOLEAN DEFAULT true
);

CREATE TABLE jobs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_id UUID NOT NULL REFERENCES branches(id),
  booking_id UUID REFERENCES bookings(id),   -- NULL = manual job
  bay_id UUID REFERENCES bays(id),
  technician_id UUID REFERENCES technicians(id),
  car_plate TEXT NOT NULL,
  service_type TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending','assigned','in_progress','waiting_parts','done','cancelled')),
  notes TEXT,
  assigned_at TIMESTAMPTZ,
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);
```

Seed 5 bays per branch in `init.sql`. Seed a few test technicians per branch.

Note: `qc` status removed — foreman IS the technician, no separate QC step needed.

---

#### 2. New service: `services/job-service/` (Go/Gin :8085)

Module: `github.com/neroki/perodua-qms/services/job-service`. Mirror structure of queue-service.

**Endpoints** (all require `Authorization` header — same placeholder middleware):

- `GET /api/v1/technicians?branch_id=` → list active technicians
- `GET /api/v1/bays?branch_id=` → list bays; each bay includes embedded current job (LEFT JOIN jobs WHERE status NOT IN ('done','cancelled'))
- `GET /api/v1/jobs/unassigned?branch_id=` → jobs with status='pending', ordered by created_at ASC
- `GET /api/v1/jobs/my?technician_id=` → single active job for this technician (status NOT IN ('done','cancelled')); returns 404 if none
- `POST /api/v1/jobs` → create manual job; body: `{branch_id, car_plate, service_type, booking_id?}`; status defaults to 'pending'
- `PUT /api/v1/jobs/:id/claim` → technician claims a pending job; body: `{technician_id, bay_id}`; sets status→'assigned', assigned_at=now(); returns 409 if technician already has active job
- `PUT /api/v1/jobs/:id/status` → update status; body: `{status, notes?}`; enforce valid transitions server-side:
  - assigned → in_progress (sets started_at)
  - in_progress → waiting_parts
  - in_progress → done (sets completed_at)
  - waiting_parts → in_progress
  - any → cancelled
  - return 422 for invalid transition
- `GET /api/v1/jobs?branch_id=&status=` → general job list (used by staff-dashboard overview if needed)

**Status transition guard** in handler: map of `allowedNext[current] = []next`; return 422 with message if transition not in map.

---

#### 3. NGINX — append to `infra/nginx/nginx.conf`

Add upstream `job_service { server job-service:8085; }`.
Route `/api/v1/jobs/`, `/api/v1/bays/`, `/api/v1/technicians/` → job_service.

---

#### 4. Docker Compose — append to `infra/docker-compose.yml`

Add `job-service` container: build `./services/job-service`, expose 8085, env `DATABASE_URL`, depends_on postgres. Mirror queue-service block exactly.

---

#### 5. Tauri app: `apps/bay-manager/` (replace existing files)

**Single role, two screens only.** Delete `ModeHome.tsx`, `ForemanBayBoard.tsx`, `TechMyJob.tsx` — replace with:

```
apps/bay-manager/src/
├── App.tsx              # Routes: /setup → /bay
├── lib/
│   ├── api.ts           # fetch wrapper → http://localhost/api/v1, Authorization header
│   └── notify.ts        # Tauri sendNotification wrapper
└── pages/
    ├── SetupPage.tsx
    └── BayPage.tsx
```

**`tauri.conf.json`**: `fullscreen: true`, `resizable: false`. Enable `tauri-plugin-notification`.

**`src-tauri/src/main.rs`**: `tauri::Builder::default().plugin(tauri_plugin_notification::init()).run(...)` only. No custom commands.

**`SetupPage.tsx`** (shown on first launch; accessible via "Change" link from BayPage):
- Two dropdowns: name (`GET /technicians?branch_id=`) + bay (`GET /bays?branch_id=`)
- branch_id hardcoded per installation (env var `VITE_BRANCH_ID`)
- "Start" → saves `{technician_id, bay_id, branch_id}` to localStorage → navigate to `/bay`

**`BayPage.tsx`** (main screen, permanent, dark mode, polls every 15s via `setInterval`):

Top half — **Current Job**:
- `GET /jobs/my?technician_id=` every 15s
- Active job: car plate (2xl bold), service type, bay label, notes, elapsed timer (computed client-side from started_at)
- Status buttons (min-h-12, full-width):
  - assigned: [Start Job] → PUT status=in_progress
  - in_progress: [Parts Needed] + [Mark Done] side by side
  - waiting_parts: [Resume Work]
  - done: no buttons; shows "Completed at HH:mm" + "Ready for next job"
- Buttons disabled while fetch in-flight; show spinner inside button

Bottom half — **Available Jobs** (dimmed + pointer-events-none when current job is in_progress or waiting_parts):
- `GET /jobs/unassigned?branch_id=` every 15s
- List rows: car plate, service type, booking time or "Walk-in", source badge
- Each row has [Claim] button → PUT /jobs/:id/claim `{technician_id, bay_id}`
- On 409 (already has active job): toast "Finish your current job first"
- On success: refetch both sections immediately

**OS notification**: on each poll of unassigned jobs, if count increased vs previous poll → `sendNotification("New job available")`.

**"Change identity" link** fixed bottom-left → navigate to `/setup`.

---

#### 6. staff-dashboard cleanup

Remove `ForemanBayBoard.tsx` and `TechMyJob.tsx` from `apps/staff-dashboard/src/pages/` — those roles now belong entirely to the Tauri app. Remove their routes from `App.tsx`. Staff dashboard retains only: Login + QueueBoard.

Update `apps/staff-dashboard/src/types/` — remove `job.ts` if it was only used by the removed pages.

---

#### 7. CI — `.github/workflows/job-service.yml`

Mirror `queue-service.yml`: trigger on `services/job-service/**` changes, run `go vet ./...` + `go test ./...`.

## Decisions Log
- 2026-05-13: Staff queue endpoints (`/queue/active`, `/queue/call-next`) still require `Authorization` header (placeholder validation).
- 2026-05-13: Flutter customer queue UX uses `/queue/*` routes, `geolocator`, counter ticket mocks `A-###`; walk-in screens removed from prototype.
- 2026-05-13: Flutter prototype uses `AppTheme.dark()`, `AppTokensDark`, `ThemeMode.system`, and theme-driven surfaces for dark mode.
- 2026-05-15: Foreman bay job management: `job-service` :8085 + `apps/bay-manager/` Tauri v2 desktop (Windows workstation, kiosk/fullscreen); foreman assigns from queue or manual; technicians self-update status; REST poll 15s + OS notifications on status change.
- 2026-05-15: Bay Manager single role: foreman = technician; worker claims own jobs + self-updates status; no mode selector; `ModeHome`, `ForemanBayBoard`, `TechMyJob` replaced by `SetupPage` + `BayPage` only.

## Known Issues
- 2026-05-13: `ValidatePCircleToken` is header-presence only for staff routes.
- 2026-05-13: Flutter `ApiService` mocks do not hit the network — replace with HTTP client for integration testing.
- 2026-05-13: Existing Docker Postgres volumes need reset (or manual migration) to apply the replaced `init.sql` schema.
- 2026-05-13: Staff-dashboard `/login` still uses a fake token placeholder.
- 2026-05-13: Admin portal and shadcn/ui component wiring still pending; staff queue + bay pages now use Tailwind only.

## Manual Follow-up Checklist
1. `go mod tidy` in `services/queue-service` and `services/branch-service` (and other services if touched).
2. `flutter pub get` in `apps/mobile`; replace mock `ApiService` with HTTP calls against NGINX `:80` when ready.
3. `npm install` in `apps/staff-dashboard` and `apps/admin-portal` when working on web UIs.
4. Copy `.env.example` → `.env`; ensure `DATABASE_URL` for queue + branch services in Docker.
5. `docker compose -f infra/docker-compose.yml up` on a fresh volume to validate schema + seed branches.
6. Wire Tailwind + shadcn/ui into both web apps.
7. Replace `ValidatePCircleToken` once the staff auth spec is fixed.
