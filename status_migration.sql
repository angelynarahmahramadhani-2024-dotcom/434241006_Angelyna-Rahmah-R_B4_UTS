-- =====================================================
-- MIGRASI STATUS TIKET: resolved → assigned
-- SRS FR-009: open → assigned → in_progress → closed
-- 
-- Jalankan di Supabase SQL Editor
-- =====================================================

-- 1) Migrasi data: ubah semua tiket 'resolved' menjadi 'closed'
UPDATE tickets SET status = 'closed' WHERE status = 'resolved';

-- 2) Hapus CHECK constraint lama (jika ada)
ALTER TABLE tickets DROP CONSTRAINT IF EXISTS tickets_status_check;

-- 3) Tambah CHECK constraint baru sesuai SRS FR-009
ALTER TABLE tickets ADD CONSTRAINT tickets_status_check 
  CHECK (status IN ('open', 'assigned', 'in_progress', 'closed'));

-- 4) (Opsional) Update assignee log: tiket yang sudah punya assignee 
--    tapi status masih 'open' bisa diubah ke 'assigned'
UPDATE tickets 
SET status = 'assigned' 
WHERE assignee_id IS NOT NULL 
  AND status = 'open';

-- =====================================================
-- VERIFIKASI
-- =====================================================
-- Cek distribusi status setelah migrasi:
-- SELECT status, COUNT(*) FROM tickets GROUP BY status;
