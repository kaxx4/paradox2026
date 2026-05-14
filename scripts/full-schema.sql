-- WEBV2 — Complete schema across all 4 PRDs
-- Run in Supabase SQL editor: https://supabase.com/dashboard/project/drvucogrjphctwfealxd/sql
-- Idempotent — safe to re-run

-- ── Already exists (reference) ─────────────────────────────────────────
-- paradox_events, paradox_registrations, paradox_updates, paradox_inquiries, paradox_scores

-- ── 1. Contact messages ────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS paradox_contact_messages (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name          TEXT NOT NULL,
  email         TEXT NOT NULL,
  message       TEXT NOT NULL,
  inquiry_type  TEXT NOT NULL DEFAULT 'event',
  status        TEXT NOT NULL DEFAULT 'new',
  notes         TEXT,
  created_at    TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE paradox_contact_messages ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "public_insert_contact" ON paradox_contact_messages;
DROP POLICY IF EXISTS "auth_full_contact"     ON paradox_contact_messages;
CREATE POLICY "public_insert_contact" ON paradox_contact_messages FOR INSERT TO anon          WITH CHECK (true);
CREATE POLICY "auth_full_contact"     ON paradox_contact_messages FOR ALL    TO authenticated USING (true) WITH CHECK (true);

-- ── 2. Volunteers ──────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS paradox_volunteers (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name          TEXT NOT NULL,
  email         TEXT NOT NULL,
  phone         TEXT NOT NULL,
  school        TEXT,
  role_pref     TEXT NOT NULL DEFAULT 'support',  -- 'setup' | 'registration' | 'stalls' | 'support' | 'event_specific'
  availability  TEXT[] NOT NULL DEFAULT '{}',     -- e.g. ['Jun 2', 'Jun 3']
  skills        TEXT,
  referral      TEXT,
  status        TEXT NOT NULL DEFAULT 'new',      -- 'new' | 'briefed' | 'confirmed' | 'attended' | 'no_show'
  notes         TEXT,
  created_at    TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE paradox_volunteers ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "public_insert_volunteers" ON paradox_volunteers;
DROP POLICY IF EXISTS "auth_full_volunteers"     ON paradox_volunteers;
CREATE POLICY "public_insert_volunteers" ON paradox_volunteers FOR INSERT TO anon          WITH CHECK (true);
CREATE POLICY "auth_full_volunteers"     ON paradox_volunteers FOR ALL    TO authenticated USING (true) WITH CHECK (true);

-- ── 3. Winners ─────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS paradox_winners (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id      UUID NOT NULL REFERENCES paradox_events(id),
  event_name    TEXT NOT NULL,
  rank          INT NOT NULL,                    -- 1, 2, 3
  winner_name   TEXT NOT NULL,
  school        TEXT,
  prize         TEXT,
  photo_url     TEXT,                             -- public Supabase storage URL
  published     BOOLEAN NOT NULL DEFAULT false,
  published_at  TIMESTAMPTZ,
  created_at    TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE paradox_winners ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "public_read_winners" ON paradox_winners;
DROP POLICY IF EXISTS "auth_full_winners"   ON paradox_winners;
CREATE POLICY "public_read_winners" ON paradox_winners FOR SELECT USING (published = true);
CREATE POLICY "auth_full_winners"   ON paradox_winners FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- ── 4. Blog posts ──────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS paradox_blog_posts (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug          TEXT UNIQUE NOT NULL,
  title         TEXT NOT NULL,
  excerpt       TEXT,
  body          TEXT NOT NULL,                    -- markdown / plain
  author        TEXT,
  tag           TEXT NOT NULL DEFAULT 'announcement',
  -- 'hype' | 'behind' | 'rules' | 'impact' | 'announcement'
  cover_color   TEXT,                             -- hex e.g. '#FF3EA5' for header card
  published     BOOLEAN NOT NULL DEFAULT false,
  published_at  TIMESTAMPTZ,
  views         INT NOT NULL DEFAULT 0,
  created_at    TIMESTAMPTZ DEFAULT NOW(),
  updated_at    TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE paradox_blog_posts ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "public_read_blog" ON paradox_blog_posts;
DROP POLICY IF EXISTS "auth_full_blog"   ON paradox_blog_posts;
CREATE POLICY "public_read_blog" ON paradox_blog_posts FOR SELECT USING (published = true);
CREATE POLICY "auth_full_blog"   ON paradox_blog_posts FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- ── 5. Site settings (key/value JSON) ──────────────────────────────────
CREATE TABLE IF NOT EXISTS paradox_site_settings (
  key           TEXT PRIMARY KEY,
  value         JSONB NOT NULL,
  updated_at    TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE paradox_site_settings ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "public_read_settings" ON paradox_site_settings;
DROP POLICY IF EXISTS "auth_full_settings"   ON paradox_site_settings;
CREATE POLICY "public_read_settings" ON paradox_site_settings FOR SELECT USING (true);
CREATE POLICY "auth_full_settings"   ON paradox_site_settings FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- Seed homepage / afterparty defaults if rows don't exist
INSERT INTO paradox_site_settings (key, value)
VALUES
  ('homepage', '{"stats":{"students":"1,200+","schools":"25","events":"12","prize_pool":"₹51k"}}'::jsonb),
  ('afterparty', '{"date":"June 7, 2026","time":"8:00 PM onwards","venue":"TBA","dress_code":"TBA","phase1_price":"TBA","phase2_price":"TBA","door_price":"TBA"}'::jsonb)
ON CONFLICT (key) DO NOTHING;

-- ── 6. Audit log ───────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS paradox_audit_log (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_email   TEXT,                             -- auth.users.email at time of action
  action        TEXT NOT NULL,                    -- 'mark_paid' | 'mark_attended' | 'post_update' | 'delete_update' | etc
  resource      TEXT,                             -- 'registration' | 'update' | 'score' | etc
  resource_id   TEXT,
  details       JSONB,
  created_at    TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_audit_log_created_at ON paradox_audit_log (created_at DESC);
ALTER TABLE paradox_audit_log ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "auth_read_audit"   ON paradox_audit_log;
DROP POLICY IF EXISTS "auth_insert_audit" ON paradox_audit_log;
CREATE POLICY "auth_read_audit"   ON paradox_audit_log FOR SELECT TO authenticated USING (true);
CREATE POLICY "auth_insert_audit" ON paradox_audit_log FOR INSERT TO authenticated WITH CHECK (true);
