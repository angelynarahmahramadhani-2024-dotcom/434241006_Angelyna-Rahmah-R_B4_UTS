-- ═══════════════════════════════════════════════════════════════
-- SUPABASE SCHEMA - Helpdesk E-Ticketing System
-- Universitas Airlangga
-- ═══════════════════════════════════════════════════════════════
-- Jalankan SQL ini di Supabase SQL Editor (Dashboard → SQL Editor → New Query)

-- ── 1. TABEL USERS ──
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY DEFAULT ('usr-' || substr(gen_random_uuid()::text, 1, 8)),
  username TEXT UNIQUE NOT NULL,
  full_name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL DEFAULT 'password123',
  role TEXT NOT NULL DEFAULT 'user' CHECK (role IN ('admin', 'helpdesk', 'user')),
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ── 2. TABEL TICKETS ──
CREATE TABLE IF NOT EXISTS tickets (
  id SERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('network', 'hardware', 'software', 'account', 'general')),
  priority TEXT NOT NULL DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'critical')),
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'in_progress', 'resolved', 'closed')),
  reporter_id TEXT NOT NULL REFERENCES users(id),
  reporter_name TEXT,
  assignee_id TEXT REFERENCES users(id),
  assignee_name TEXT,
  attachment_urls TEXT[] DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ── 3. TABEL COMMENTS ──
CREATE TABLE IF NOT EXISTS comments (
  id SERIAL PRIMARY KEY,
  ticket_id INTEGER NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
  author_id TEXT NOT NULL REFERENCES users(id),
  author_name TEXT NOT NULL,
  author_role TEXT,
  body TEXT NOT NULL,
  attachment_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ── 4. TABEL TICKET_LOGS ──
CREATE TABLE IF NOT EXISTS ticket_logs (
  id SERIAL PRIMARY KEY,
  ticket_id INTEGER NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
  actor_id TEXT NOT NULL REFERENCES users(id),
  actor_name TEXT NOT NULL,
  action TEXT NOT NULL CHECK (action IN ('created', 'status_changed', 'assigned', 'commented')),
  old_value TEXT,
  new_value TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ── 5. TABEL NOTIFICATIONS ──
CREATE TABLE IF NOT EXISTS notifications (
  id SERIAL PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id),
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  ticket_id INTEGER REFERENCES tickets(id) ON DELETE SET NULL,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ═══════════════════════════════════════════════════════════════
-- INDEXES
-- ═══════════════════════════════════════════════════════════════
CREATE INDEX IF NOT EXISTS idx_tickets_reporter ON tickets(reporter_id);
CREATE INDEX IF NOT EXISTS idx_tickets_assignee ON tickets(assignee_id);
CREATE INDEX IF NOT EXISTS idx_tickets_status ON tickets(status);
CREATE INDEX IF NOT EXISTS idx_comments_ticket ON comments(ticket_id);
CREATE INDEX IF NOT EXISTS idx_ticket_logs_ticket ON ticket_logs(ticket_id);
CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_read ON notifications(user_id, is_read);

-- ═══════════════════════════════════════════════════════════════
-- ROW LEVEL SECURITY (RLS)
-- ═══════════════════════════════════════════════════════════════
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE ticket_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Policy: Allow all operations for anon key (simplified for demo)
CREATE POLICY "Allow all for users" ON users FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for tickets" ON tickets FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for comments" ON comments FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for ticket_logs" ON ticket_logs FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for notifications" ON notifications FOR ALL USING (true) WITH CHECK (true);

-- ═══════════════════════════════════════════════════════════════
-- SEED DATA (Data Demo)
-- ═══════════════════════════════════════════════════════════════

-- Users
INSERT INTO users (id, username, full_name, email, password, role, created_at) VALUES
  ('usr-001', 'admin', 'Admin Sistem', 'admin@unair.ac.id', 'admin123', 'admin', '2026-01-01T00:00:00Z'),
  ('usr-002', 'helpdesk1', 'Budi Santoso', 'budi@unair.ac.id', 'helpdesk123', 'helpdesk', '2026-01-01T00:00:00Z'),
  ('usr-003', 'user1', 'Siti Rahayu', 'siti@unair.ac.id', 'user123', 'user', '2026-02-15T00:00:00Z'),
  ('usr-004', 'user2', 'Ahmad Pratama', 'ahmad@unair.ac.id', 'user123', 'user', '2026-03-01T00:00:00Z')
ON CONFLICT (id) DO NOTHING;

-- Tickets
INSERT INTO tickets (id, title, description, category, priority, status, reporter_id, reporter_name, assignee_id, assignee_name, created_at, updated_at) VALUES
  (1, 'Tidak bisa akses WiFi kampus', 'Sejak pagi ini saya tidak bisa terhubung ke jaringan WiFi kampus di Gedung A lantai 3. Sudah coba restart laptop dan reconnect tapi tetap gagal. Error message: "Authentication failed".', 'network', 'high', 'in_progress', 'usr-003', 'Siti Rahayu', 'usr-002', 'Budi Santoso', NOW() - INTERVAL '5 hours', NOW() - INTERVAL '2 hours'),
  (2, 'Printer lantai 2 error paper jam', 'Printer HP LaserJet di ruang dosen lantai 2 mengalami paper jam. Sudah dicoba buka tray tapi kertas macet di dalam. Butuh bantuan teknisi.', 'hardware', 'medium', 'open', 'usr-004', 'Ahmad Pratama', NULL, NULL, NOW() - INTERVAL '3 hours', NOW() - INTERVAL '3 hours'),
  (3, 'Install Microsoft Office di Lab Komputer', 'Mohon diinstallkan Microsoft Office 2021 di 20 komputer lab komputer 1 untuk kebutuhan praktikum mata kuliah Pengantar Teknologi Informasi.', 'software', 'medium', 'open', 'usr-003', 'Siti Rahayu', NULL, NULL, NOW() - INTERVAL '1 day', NOW() - INTERVAL '1 day'),
  (4, 'Reset password email kampus', 'Saya lupa password email kampus (@unair.ac.id). Mohon di-reset agar bisa login kembali ke portal akademik.', 'account', 'high', 'resolved', 'usr-004', 'Ahmad Pratama', 'usr-002', 'Budi Santoso', NOW() - INTERVAL '2 days', NOW() - INTERVAL '1 day'),
  (5, 'Monitor komputer no 5 tidak menyala', 'Monitor di komputer nomor 5 di Lab Jaringan tidak mau menyala. Lampu indikator berkedip orange. Sudah coba ganti kabel power tapi tetap tidak bisa.', 'hardware', 'low', 'closed', 'usr-003', 'Siti Rahayu', 'usr-001', 'Admin Sistem', NOW() - INTERVAL '5 days', NOW() - INTERVAL '3 days'),
  (6, 'VPN kampus not working', 'VPN kampus tidak bisa digunakan untuk akses jurnal dari luar. Error: Connection timed out. Sudah update client VPN ke versi terbaru.', 'network', 'critical', 'in_progress', 'usr-004', 'Ahmad Pratama', 'usr-002', 'Budi Santoso', NOW() - INTERVAL '8 hours', NOW() - INTERVAL '1 hour'),
  (7, 'Request akses ke server development', 'Mohon diberikan akses SSH ke server development untuk proyek tugas akhir. IP server: 192.168.1.100.', 'account', 'medium', 'open', 'usr-003', 'Siti Rahayu', NULL, NULL, NOW() - INTERVAL '12 hours', NOW() - INTERVAL '12 hours'),
  (8, 'Update antivirus di semua PC lab', 'Antivirus di PC lab komputer 2 sudah expired. Perlu diupdate lisensi dan database virus untuk keamanan.', 'software', 'high', 'resolved', 'usr-004', 'Ahmad Pratama', 'usr-001', 'Admin Sistem', NOW() - INTERVAL '3 days', NOW() - INTERVAL '1 day')
ON CONFLICT (id) DO NOTHING;

-- Reset sequence for tickets
SELECT setval('tickets_id_seq', (SELECT MAX(id) FROM tickets));

-- Comments
INSERT INTO comments (id, ticket_id, author_id, author_name, author_role, body, created_at) VALUES
  (1, 1, 'usr-003', 'Siti Rahayu', 'user', 'Masalah ini sudah terjadi sejak pagi. Teman-teman saya juga mengalami hal yang sama.', NOW() - INTERVAL '4 hours 30 minutes'),
  (2, 1, 'usr-002', 'Budi Santoso', 'helpdesk', 'Baik, kami sudah menerima laporan ini. Sedang dilakukan pengecekan pada access point di Gedung A lantai 3. Mohon ditunggu ya.', NOW() - INTERVAL '3 hours'),
  (3, 1, 'usr-002', 'Budi Santoso', 'helpdesk', 'Update: Ditemukan masalah pada konfigurasi RADIUS server. Sedang dalam proses perbaikan.', NOW() - INTERVAL '1 hour'),
  (4, 6, 'usr-002', 'Budi Santoso', 'helpdesk', 'Kami sedang melakukan maintenance pada server VPN. Estimasi selesai dalam 2 jam.', NOW() - INTERVAL '2 hours')
ON CONFLICT (id) DO NOTHING;

SELECT setval('comments_id_seq', (SELECT MAX(id) FROM comments));

-- Ticket Logs
INSERT INTO ticket_logs (id, ticket_id, actor_id, actor_name, action, old_value, new_value, created_at) VALUES
  (1, 1, 'usr-003', 'Siti Rahayu', 'created', NULL, NULL, NOW() - INTERVAL '5 hours'),
  (2, 1, 'usr-001', 'Admin Sistem', 'assigned', NULL, 'Budi Santoso', NOW() - INTERVAL '4 hours'),
  (3, 1, 'usr-002', 'Budi Santoso', 'status_changed', 'Baru', 'Diproses', NOW() - INTERVAL '3 hours'),
  (4, 1, 'usr-002', 'Budi Santoso', 'commented', NULL, NULL, NOW() - INTERVAL '1 hour')
ON CONFLICT (id) DO NOTHING;

SELECT setval('ticket_logs_id_seq', (SELECT MAX(id) FROM ticket_logs));

-- Notifications
INSERT INTO notifications (id, user_id, title, body, ticket_id, is_read, created_at) VALUES
  (1, 'usr-003', 'Tiket #1 sedang diproses', 'Budi Santoso sedang menangani tiket "Tidak bisa akses WiFi kampus"', 1, FALSE, NOW() - INTERVAL '2 hours'),
  (2, 'usr-003', 'Komentar baru di tiket #1', 'Budi Santoso menambahkan komentar pada tiket Anda', 1, FALSE, NOW() - INTERVAL '1 hour'),
  (3, 'usr-003', 'Tiket #4 telah diselesaikan', 'Tiket "Reset password email kampus" telah diselesaikan', 4, TRUE, NOW() - INTERVAL '1 day'),
  (4, 'usr-004', 'Tiket baru #7 dibuat', 'Siti Rahayu membuat tiket "Request akses ke server development"', 7, TRUE, NOW() - INTERVAL '12 hours'),
  (5, 'usr-004', 'Tiket #8 telah diselesaikan', 'Admin Sistem menyelesaikan tiket "Update antivirus di semua PC lab"', 8, TRUE, NOW() - INTERVAL '1 day 4 hours')
ON CONFLICT (id) DO NOTHING;

SELECT setval('notifications_id_seq', (SELECT MAX(id) FROM notifications));
