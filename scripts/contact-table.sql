-- Run in Supabase SQL editor: https://supabase.com/dashboard/project/drvucogrjphctwfealxd/sql

CREATE TABLE IF NOT EXISTS paradox_contact_messages (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name          TEXT NOT NULL,
  email         TEXT NOT NULL,
  message       TEXT NOT NULL,
  inquiry_type  TEXT NOT NULL DEFAULT 'event',
  status        TEXT NOT NULL DEFAULT 'new',  -- 'new' | 'replied' | 'closed'
  notes         TEXT,
  created_at    TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE paradox_contact_messages ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "public_insert_contact" ON paradox_contact_messages;
DROP POLICY IF EXISTS "auth_full_contact"     ON paradox_contact_messages;
CREATE POLICY "public_insert_contact" ON paradox_contact_messages FOR INSERT TO anon WITH CHECK (true);
CREATE POLICY "auth_full_contact"     ON paradox_contact_messages FOR ALL    TO authenticated USING (true) WITH CHECK (true);
