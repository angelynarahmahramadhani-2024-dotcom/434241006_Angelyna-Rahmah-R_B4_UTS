-- =====================================================
-- FIX USERS: Masukkan/update profil user ke tabel users
-- Jalankan di Supabase SQL Editor
-- =====================================================

-- Langsung UPSERT (insert atau update jika sudah ada)
INSERT INTO users (id, username, full_name, email, role, is_active) VALUES
  ('2e6ab2e2-a31d-4468-a9b1-1ce4dcf39018', 'admin',  'Administrator',   'admin@mail.com', 'admin',    true),
  ('d7d735c1-93ca-40dd-b28d-9fe983d5f57e', 'angel',  'Angelyna Rahmah',  'angel@mail.com', 'user',     true),
  ('6f8468bd-c540-4d6c-bb12-2d9247d900e1', 'fahmi',  'Fahmi Helpdesk',   'fahmi@mail.com', 'helpdesk', true),
  ('007dda9a-58d7-453c-af23-90539fae34cf', 'putri',  'Putri User',       'putri@mail.com', 'user',     true)
ON CONFLICT (id) DO UPDATE SET
  username  = EXCLUDED.username,
  full_name = EXCLUDED.full_name,
  email     = EXCLUDED.email,
  role      = EXCLUDED.role,
  is_active = EXCLUDED.is_active;

-- Buat RPC function untuk lookup username → email
CREATE OR REPLACE FUNCTION get_email_by_username(p_username TEXT)
RETURNS TEXT AS $$
  SELECT email FROM users WHERE username = p_username LIMIT 1;
$$ LANGUAGE sql SECURITY DEFINER;

-- Verifikasi
SELECT id, username, full_name, email, role, is_active FROM users ORDER BY role;
