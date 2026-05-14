-- WEBV2 Supabase setup — run once in https://supabase.com/dashboard/project/drvucogrjphctwfealxd/sql

-- 1. Scores table (if not already created in WEBV1)
CREATE TABLE IF NOT EXISTS paradox_scores (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES paradox_events(id),
  event_name TEXT NOT NULL,
  team_name TEXT NOT NULL,
  school TEXT NOT NULL,
  score TEXT,
  position INT,
  round TEXT NOT NULL DEFAULT 'Finals',
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE paradox_scores ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "public_read" ON paradox_scores;
CREATE POLICY "public_read" ON paradox_scores FOR SELECT USING (true);

-- 2. Auth-based write policies (replaces HMAC cookie auth)
-- Any authenticated user can write. Only the admin will be authenticated.

-- registrations: public can INSERT (register form), auth can read/update/delete
DROP POLICY IF EXISTS "public_insert_registrations" ON paradox_registrations;
DROP POLICY IF EXISTS "auth_write_registrations" ON paradox_registrations;
CREATE POLICY "public_insert_registrations" ON paradox_registrations FOR INSERT TO anon WITH CHECK (true);
CREATE POLICY "auth_write_registrations" ON paradox_registrations FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- updates: auth can do anything, public reads
DROP POLICY IF EXISTS "auth_write_updates" ON paradox_updates;
CREATE POLICY "auth_write_updates" ON paradox_updates FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- inquiries: public can INSERT (sponsor form), auth can read/update/delete
ALTER TABLE paradox_inquiries ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "public_insert_inquiries" ON paradox_inquiries;
DROP POLICY IF EXISTS "auth_full_inquiries" ON paradox_inquiries;
CREATE POLICY "public_insert_inquiries" ON paradox_inquiries FOR INSERT TO anon WITH CHECK (true);
CREATE POLICY "auth_full_inquiries" ON paradox_inquiries FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- scores: auth writes
DROP POLICY IF EXISTS "auth_write_scores" ON paradox_scores;
CREATE POLICY "auth_write_scores" ON paradox_scores FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- events: auth writes
DROP POLICY IF EXISTS "auth_write_events" ON paradox_events;
CREATE POLICY "auth_write_events" ON paradox_events FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- 3. CREATE THE ADMIN USER
-- After running the above, go to:
-- https://supabase.com/dashboard/project/drvucogrjphctwfealxd/auth/users
-- Click "Add user" → "Create new user"
-- Email: admin@paradox.local (or your preferred email)
-- Password: [your secure password]
-- Auto-confirm: ✓ ENABLED (since we're not sending emails)
