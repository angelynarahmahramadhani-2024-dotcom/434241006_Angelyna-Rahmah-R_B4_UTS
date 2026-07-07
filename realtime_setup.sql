-- =====================================================
-- REALTIME SETUP: Aktifkan Supabase Realtime untuk tabel notifications
-- Jalankan query ini di Supabase SQL Editor
-- =====================================================

-- Aktifkan realtime replication untuk tabel notifications
ALTER PUBLICATION supabase_realtime ADD TABLE notifications;
