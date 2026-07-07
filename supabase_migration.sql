-- ═══════════════════════════════════════════════════════════════
-- MIGRATION: Supabase Auth + RLS + Storage
-- Helpdesk E-Ticketing System — Universitas Airlangga
-- ═══════════════════════════════════════════════════════════════
--
-- INSTRUKSI:
--   1. Jalankan SELURUH script ini di Supabase SQL Editor
--      (Dashboard → SQL Editor → New Query → Paste → Run)
--   2. Setelah berhasil, buat auth users di Dashboard → Authentication
--   3. Lalu jalankan seed data di bagian bawah file ini
--
-- ═══════════════════════════════════════════════════════════════


-- ══════════════════════════════════════════
-- BAGIAN 1: HAPUS DATA LAMA & POLICY LAMA
-- ══════════════════════════════════════════

-- Hapus semua data lama (akan di-seed ulang dengan auth UIDs)
TRUNCATE notifications, ticket_logs, comments, tickets, users CASCADE;

-- Hapus RLS policies lama (yang pakai USING(true))
DROP POLICY IF EXISTS "Allow all for users" ON users;
DROP POLICY IF EXISTS "Allow all for tickets" ON tickets;
DROP POLICY IF EXISTS "Allow all for comments" ON comments;
DROP POLICY IF EXISTS "Allow all for ticket_logs" ON ticket_logs;
DROP POLICY IF EXISTS "Allow all for notifications" ON notifications;

-- Reset sequences
SELECT setval('tickets_id_seq', 1, false);
SELECT setval('comments_id_seq', 1, false);
SELECT setval('ticket_logs_id_seq', 1, false);
SELECT setval('notifications_id_seq', 1, false);


-- ══════════════════════════════════════════
-- BAGIAN 2: UBAH SCHEMA TABEL USERS
-- ══════════════════════════════════════════

-- Hapus kolom password (auth sekarang ditangani Supabase Auth)
ALTER TABLE users DROP COLUMN IF EXISTS password;

-- Tambah kolom is_active untuk soft-delete / nonaktifkan user
ALTER TABLE users ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT TRUE;

-- Hapus default ID lama (ID sekarang = auth.uid() dari Supabase Auth)
ALTER TABLE users ALTER COLUMN id DROP DEFAULT;


-- ══════════════════════════════════════════
-- BAGIAN 3: HELPER FUNCTIONS (RPC)
-- ══════════════════════════════════════════

-- Fungsi untuk mendapatkan role user yang sedang login
-- SECURITY DEFINER agar bypass RLS (dipakai oleh RLS policies)
CREATE OR REPLACE FUNCTION get_user_role()
RETURNS TEXT AS $$
  SELECT role FROM public.users WHERE id = auth.uid()::text LIMIT 1;
$$ LANGUAGE SQL SECURITY DEFINER STABLE;

-- Fungsi untuk lookup email berdasarkan username (untuk login via username)
-- SECURITY DEFINER agar bisa dipanggil sebelum login (oleh anon client)
CREATE OR REPLACE FUNCTION get_email_by_username(p_username TEXT)
RETURNS TEXT AS $$
  SELECT email FROM public.users
  WHERE username = p_username AND is_active = TRUE
  LIMIT 1;
$$ LANGUAGE SQL SECURITY DEFINER;


-- ══════════════════════════════════════════
-- BAGIAN 4: RLS POLICIES
-- ══════════════════════════════════════════

-- Pastikan RLS aktif di semua tabel
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE ticket_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- ── USERS ──────────────────────────────────
-- Semua user authenticated bisa baca daftar user (untuk assign, komentar, dll)
CREATE POLICY "users_select" ON users FOR SELECT
  TO authenticated USING (true);

-- User hanya bisa insert profil sendiri (saat register, id = auth.uid())
CREATE POLICY "users_insert" ON users FOR INSERT
  TO authenticated WITH CHECK (id = auth.uid()::text);

-- User bisa update profil sendiri; Admin bisa update semua
CREATE POLICY "users_update" ON users FOR UPDATE
  TO authenticated USING (
    id = auth.uid()::text OR get_user_role() = 'admin'
  );

-- ── TICKETS ────────────────────────────────
-- Semua user authenticated bisa baca tiket (filter per-role dilakukan di app)
CREATE POLICY "tickets_select" ON tickets FOR SELECT
  TO authenticated USING (true);

-- Semua user authenticated bisa buat tiket
CREATE POLICY "tickets_insert" ON tickets FOR INSERT
  TO authenticated WITH CHECK (true);

-- Update: admin, helpdesk assigned, atau reporter
CREATE POLICY "tickets_update" ON tickets FOR UPDATE
  TO authenticated USING (
    get_user_role() = 'admin'
    OR assignee_id = auth.uid()::text
    OR reporter_id = auth.uid()::text
  );

-- Delete: hanya admin
CREATE POLICY "tickets_delete" ON tickets FOR DELETE
  TO authenticated USING (get_user_role() = 'admin');

-- ── COMMENTS ───────────────────────────────
CREATE POLICY "comments_select" ON comments FOR SELECT
  TO authenticated USING (true);

CREATE POLICY "comments_insert" ON comments FOR INSERT
  TO authenticated WITH CHECK (true);

-- ── TICKET_LOGS ────────────────────────────
CREATE POLICY "ticket_logs_select" ON ticket_logs FOR SELECT
  TO authenticated USING (true);

CREATE POLICY "ticket_logs_insert" ON ticket_logs FOR INSERT
  TO authenticated WITH CHECK (true);

-- ── NOTIFICATIONS ──────────────────────────
-- User hanya bisa baca notifikasi miliknya sendiri
CREATE POLICY "notifications_select" ON notifications FOR SELECT
  TO authenticated USING (user_id = auth.uid()::text);

-- Service bisa insert notifikasi untuk siapa saja
CREATE POLICY "notifications_insert" ON notifications FOR INSERT
  TO authenticated WITH CHECK (true);

-- User hanya bisa update (mark read) notifikasi miliknya
CREATE POLICY "notifications_update" ON notifications FOR UPDATE
  TO authenticated USING (user_id = auth.uid()::text);


-- ══════════════════════════════════════════
-- BAGIAN 5: STORAGE BUCKET (Lampiran Tiket)
-- ══════════════════════════════════════════

-- Buat bucket public untuk lampiran tiket
INSERT INTO storage.buckets (id, name, public)
VALUES ('ticket-attachments', 'ticket-attachments', true)
ON CONFLICT (id) DO NOTHING;

-- Hapus policy lama jika ada
DROP POLICY IF EXISTS "auth_upload" ON storage.objects;
DROP POLICY IF EXISTS "public_read" ON storage.objects;
DROP POLICY IF EXISTS "auth_delete" ON storage.objects;

-- Authenticated users bisa upload ke bucket
CREATE POLICY "auth_upload" ON storage.objects FOR INSERT
  TO authenticated WITH CHECK (bucket_id = 'ticket-attachments');

-- Semua bisa baca (bucket public)
CREATE POLICY "public_read" ON storage.objects FOR SELECT
  USING (bucket_id = 'ticket-attachments');

-- Authenticated users bisa hapus file
CREATE POLICY "auth_delete" ON storage.objects FOR DELETE
  TO authenticated USING (bucket_id = 'ticket-attachments');


-- ══════════════════════════════════════════
-- BAGIAN 6: SEED DATA (jalankan SETELAH buat auth users)
-- ══════════════════════════════════════════
-- 
-- LANGKAH:
--   1. Buka Supabase Dashboard → Authentication → Users
--   2. Klik "Add user" → "Create new user" untuk SETIAP user berikut:
--
--      | Email               | Password     | Auto Confirm ✓ |
--      |---------------------|--------------|----------------|
--      | admin@unair.ac.id   | admin123     | ✓              |
--      | budi@unair.ac.id    | helpdesk123  | ✓              |
--      | siti@unair.ac.id    | user123      | ✓              |
--      | ahmad@unair.ac.id   | user123      | ✓              |
--
--   3. Setelah ke-4 user dibuat, CATAT UID masing-masing dari kolom "User UID"
--   4. Ganti placeholder <UID_...> di bawah dengan UID yang sebenarnya
--   5. Jalankan SQL seed berikut:
--
-- UNCOMMENT dan jalankan setelah mengisi UID yang benar:
--
-- INSERT INTO users (id, username, full_name, email, role, created_at) VALUES
--   ('<UID_ADMIN>',    'admin',     'Admin Sistem',   'admin@unair.ac.id',  'admin',    '2026-01-01T00:00:00Z'),
--   ('<UID_HELPDESK>', 'helpdesk1', 'Budi Santoso',   'budi@unair.ac.id',   'helpdesk', '2026-01-01T00:00:00Z'),
--   ('<UID_USER1>',    'user1',     'Siti Rahayu',    'siti@unair.ac.id',   'user',     '2026-02-15T00:00:00Z'),
--   ('<UID_USER2>',    'user2',     'Ahmad Pratama',  'ahmad@unair.ac.id',  'user',     '2026-03-01T00:00:00Z')
-- ON CONFLICT (id) DO NOTHING;
--
-- -- Seed tiket (ganti reporter_id/assignee_id dengan UID yang sesuai)
-- INSERT INTO tickets (title, description, category, priority, status, reporter_id, reporter_name, assignee_id, assignee_name) VALUES
--   ('Tidak bisa akses WiFi kampus', 'Sejak pagi ini saya tidak bisa terhubung ke jaringan WiFi kampus.', 'network', 'high', 'in_progress', '<UID_USER1>', 'Siti Rahayu', '<UID_HELPDESK>', 'Budi Santoso'),
--   ('Printer lantai 2 error paper jam', 'Printer HP LaserJet di ruang dosen lantai 2 mengalami paper jam.', 'hardware', 'medium', 'open', '<UID_USER2>', 'Ahmad Pratama', NULL, NULL),
--   ('Install Microsoft Office di Lab', 'Mohon diinstallkan Microsoft Office 2021 di 20 komputer lab.', 'software', 'medium', 'open', '<UID_USER1>', 'Siti Rahayu', NULL, NULL),
--   ('Reset password email kampus', 'Saya lupa password email kampus. Mohon di-reset.', 'account', 'high', 'resolved', '<UID_USER2>', 'Ahmad Pratama', '<UID_HELPDESK>', 'Budi Santoso');
