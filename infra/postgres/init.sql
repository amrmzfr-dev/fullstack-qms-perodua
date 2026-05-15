-- Perodua QMS schema (anonymous customer + bookings + walk-in queue)
CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$ BEGIN
  CREATE TYPE ticket_status AS ENUM ('waiting', 'serving', 'completed', 'cancelled');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE booking_status AS ENUM ('pending', 'checked_in', 'cancelled');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE service_type AS ENUM ('basic', 'major');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS branches (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name             VARCHAR(255) NOT NULL,
  address          TEXT NOT NULL,
  state            VARCHAR(64) NOT NULL,
  is_active        BOOLEAN NOT NULL DEFAULT TRUE,
  daily_capacity   INT NOT NULL DEFAULT 30,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS service_bays (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_id   UUID NOT NULL REFERENCES branches(id) ON DELETE CASCADE,
  bay_number  INT NOT NULL,
  is_active   BOOLEAN NOT NULL DEFAULT TRUE,
  UNIQUE (branch_id, bay_number)
);

INSERT INTO branches (name, address, state, is_active, daily_capacity)
VALUES
  ('Shah Alam Service Centre', 'Lot 1, Persiaran Selangor', 'Selangor', TRUE, 30),
  ('Petaling Jaya Service Centre', 'Jalan Utara', 'Selangor', TRUE, 25),
  ('Klang Service Centre', 'Jalan Meru', 'Selangor', TRUE, 20);

CREATE TABLE IF NOT EXISTS car_models (
  id    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name  VARCHAR(64) NOT NULL UNIQUE
);

INSERT INTO car_models (name)
VALUES
  ('Axia'),
  ('Myvi'),
  ('Bezza'),
  ('Ativa'),
  ('Aruz'),
  ('Alza')
ON CONFLICT (name) DO NOTHING;

CREATE TABLE IF NOT EXISTS daily_counters (
  branch_id    UUID NOT NULL REFERENCES branches(id),
  service_type service_type NOT NULL,
  date         DATE NOT NULL DEFAULT CURRENT_DATE,
  last_number  INT NOT NULL DEFAULT 0,
  PRIMARY KEY (branch_id, service_type, date)
);

-- queue_tickets first (bookings.ticket_id references this)
CREATE TABLE IF NOT EXISTS queue_tickets (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_id      UUID NOT NULL REFERENCES branches(id),
  bay_id         UUID REFERENCES service_bays(id),
  ticket_number  VARCHAR(16) NOT NULL,
  status         ticket_status NOT NULL DEFAULT 'waiting',
  service_type   service_type NOT NULL,
  registered_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  called_at      TIMESTAMPTZ,
  completed_at   TIMESTAMPTZ
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_queue_ticket_branch_number_day
  ON queue_tickets (branch_id, ticket_number, ((registered_at AT TIME ZONE 'UTC')::date));

CREATE INDEX IF NOT EXISTS idx_tickets_branch_status ON queue_tickets(branch_id, status);

CREATE TABLE IF NOT EXISTS bookings (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_id        UUID NOT NULL REFERENCES branches(id),
  car_model_id     UUID NOT NULL REFERENCES car_models(id),
  service_type     service_type NOT NULL,
  scheduled_date   DATE NOT NULL,
  status           booking_status NOT NULL DEFAULT 'pending',
  ticket_id        UUID REFERENCES queue_tickets(id),
  device_token     VARCHAR(128) NOT NULL,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_bookings_date_branch ON bookings(scheduled_date, branch_id);
CREATE INDEX IF NOT EXISTS idx_bookings_device ON bookings(device_token);

ALTER TABLE queue_tickets
  ADD COLUMN IF NOT EXISTS booking_id UUID REFERENCES bookings(id);

CREATE INDEX IF NOT EXISTS idx_queue_tickets_booking ON queue_tickets(booking_id);

-- Foreman bay job management (job-service)
CREATE TABLE IF NOT EXISTS technicians (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_id    UUID NOT NULL REFERENCES branches(id) ON DELETE CASCADE,
  name         TEXT NOT NULL,
  employee_id  TEXT NOT NULL UNIQUE,
  is_active    BOOLEAN NOT NULL DEFAULT TRUE,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_technicians_branch ON technicians(branch_id);

CREATE TABLE IF NOT EXISTS bays (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_id   UUID NOT NULL REFERENCES branches(id) ON DELETE CASCADE,
  bay_number  INT NOT NULL,
  label       TEXT NOT NULL,
  is_active   BOOLEAN NOT NULL DEFAULT TRUE,
  UNIQUE (branch_id, bay_number)
);

CREATE INDEX IF NOT EXISTS idx_bays_branch ON bays(branch_id);

CREATE TABLE IF NOT EXISTS jobs (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_id       UUID NOT NULL REFERENCES branches(id) ON DELETE CASCADE,
  booking_id      UUID REFERENCES bookings(id),
  bay_id          UUID REFERENCES bays(id),
  technician_id   UUID REFERENCES technicians(id),
  car_plate       TEXT NOT NULL,
  service_type    TEXT NOT NULL,
  status          TEXT NOT NULL CHECK (status IN (
    'pending', 'assigned', 'in_progress', 'waiting_parts', 'qc', 'done', 'cancelled'
  )),
  notes           TEXT,
  assigned_at     TIMESTAMPTZ,
  started_at      TIMESTAMPTZ,
  completed_at    TIMESTAMPTZ,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_jobs_branch_status ON jobs(branch_id, status);
CREATE INDEX IF NOT EXISTS idx_jobs_technician ON jobs(technician_id);
CREATE INDEX IF NOT EXISTS idx_jobs_bay ON jobs(bay_id);

INSERT INTO bays (branch_id, bay_number, label, is_active)
SELECT b.id, n, 'Bay ' || n::text, TRUE
FROM branches b
CROSS JOIN generate_series(1, 5) AS n
ON CONFLICT (branch_id, bay_number) DO NOTHING;

INSERT INTO technicians (branch_id, name, employee_id, is_active)
SELECT id, 'Ahmad Rizal', 'PERODUA-SA-T01', TRUE FROM branches WHERE name = 'Shah Alam Service Centre'
ON CONFLICT (employee_id) DO NOTHING;
INSERT INTO technicians (branch_id, name, employee_id, is_active)
SELECT id, 'Siti Noraini', 'PERODUA-SA-T02', TRUE FROM branches WHERE name = 'Shah Alam Service Centre'
ON CONFLICT (employee_id) DO NOTHING;
INSERT INTO technicians (branch_id, name, employee_id, is_active)
SELECT id, 'Lee Wei Kang', 'PERODUA-SA-T03', TRUE FROM branches WHERE name = 'Shah Alam Service Centre'
ON CONFLICT (employee_id) DO NOTHING;

INSERT INTO technicians (branch_id, name, employee_id, is_active)
SELECT id, 'Kumar Selvam', 'PERODUA-PJ-T01', TRUE FROM branches WHERE name = 'Petaling Jaya Service Centre'
ON CONFLICT (employee_id) DO NOTHING;
INSERT INTO technicians (branch_id, name, employee_id, is_active)
SELECT id, 'Fatimah Zahra', 'PERODUA-PJ-T02', TRUE FROM branches WHERE name = 'Petaling Jaya Service Centre'
ON CONFLICT (employee_id) DO NOTHING;

INSERT INTO technicians (branch_id, name, employee_id, is_active)
SELECT id, 'Jason Ong', 'PERODUA-KL-T01', TRUE FROM branches WHERE name = 'Klang Service Centre'
ON CONFLICT (employee_id) DO NOTHING;
INSERT INTO technicians (branch_id, name, employee_id, is_active)
SELECT id, 'Nurul Huda', 'PERODUA-KL-T02', TRUE FROM branches WHERE name = 'Klang Service Centre'
ON CONFLICT (employee_id) DO NOTHING;
