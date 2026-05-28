CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE IF NOT EXISTS inspectors (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email         TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  name          TEXT NOT NULL,
  gate          TEXT NOT NULL DEFAULT 'Main Gate',
  created_at    TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS events (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name       TEXT NOT NULL,
  venue      TEXT NOT NULL,
  starts_at  TIMESTAMPTZ NOT NULL,
  capacity   INT NOT NULL
);

CREATE TABLE IF NOT EXISTS tickets (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code             TEXT UNIQUE NOT NULL,
  event_id         UUID NOT NULL REFERENCES events(id),
  holder_name      TEXT NOT NULL,
  seat             TEXT,
  status           TEXT NOT NULL DEFAULT 'valid'
                     CHECK (status IN ('valid', 'used', 'invalid', 'expired')),
  first_scanned_at TIMESTAMPTZ,
  first_scanned_by UUID REFERENCES inspectors(id),
  expires_at       TIMESTAMPTZ NOT NULL
);

CREATE TABLE IF NOT EXISTS scan_logs (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_id    UUID REFERENCES tickets(id),
  ticket_code  TEXT NOT NULL,
  inspector_id UUID NOT NULL REFERENCES inspectors(id),
  scanned_at   TIMESTAMPTZ DEFAULT NOW(),
  result       TEXT NOT NULL CHECK (result IN ('valid', 'used', 'invalid', 'expired'))
);

CREATE INDEX IF NOT EXISTS idx_tickets_code ON tickets(code);
CREATE INDEX IF NOT EXISTS idx_scan_logs_inspector ON scan_logs(inspector_id, scanned_at DESC);
