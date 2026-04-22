import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/tickets/domain/entities/ticket_entity.dart';
import '../../features/tickets/domain/entities/comment_entity.dart';
import '../../features/dashboard/domain/entities/ticket_stats.dart';
import '../../features/notifications/domain/entities/notification_entity.dart';
import '../../features/tracking/domain/entities/ticket_log.dart';

/// Mock data service for demo mode (tanpa koneksi Supabase)
class MockDataService {
  // ── Demo Users ──
  static final List<UserEntity> users = [
    UserEntity(
      id: 'usr-001',
      username: 'admin',
      fullName: 'Admin Sistem',
      email: 'admin@unair.ac.id',
      role: 'admin',
      createdAt: DateTime(2026, 1, 1),
    ),
    UserEntity(
      id: 'usr-002',
      username: 'helpdesk1',
      fullName: 'Budi Santoso',
      email: 'budi@unair.ac.id',
      role: 'helpdesk',
      createdAt: DateTime(2026, 1, 1),
    ),
    UserEntity(
      id: 'usr-003',
      username: 'user1',
      fullName: 'Siti Rahayu',
      email: 'siti@unair.ac.id',
      role: 'user',
      createdAt: DateTime(2026, 2, 15),
    ),
    UserEntity(
      id: 'usr-004',
      username: 'user2',
      fullName: 'Ahmad Pratama',
      email: 'ahmad@unair.ac.id',
      role: 'user',
      createdAt: DateTime(2026, 3, 1),
    ),
  ];

  // ── Demo Tickets ──
  static List<TicketEntity> get tickets => [
        TicketEntity(
          id: 1,
          title: 'Tidak bisa akses WiFi kampus',
          description:
              'Sejak pagi ini saya tidak bisa terhubung ke jaringan WiFi kampus di Gedung A lantai 3. Sudah coba restart laptop dan reconnect tapi tetap gagal. Error message: "Authentication failed".',
          category: 'network',
          priority: 'high',
          status: 'in_progress',
          reporterId: 'usr-003',
          reporterName: 'Siti Rahayu',
          assigneeId: 'usr-002',
          assigneeName: 'Budi Santoso',
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
          updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        TicketEntity(
          id: 2,
          title: 'Printer lantai 2 error paper jam',
          description:
              'Printer HP LaserJet di ruang dosen lantai 2 mengalami paper jam. Sudah dicoba buka tray tapi kertas macet di dalam. Butuh bantuan teknisi.',
          category: 'hardware',
          priority: 'medium',
          status: 'open',
          reporterId: 'usr-004',
          reporterName: 'Ahmad Pratama',
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
          updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        TicketEntity(
          id: 3,
          title: 'Install Microsoft Office di Lab Komputer',
          description:
              'Mohon diinstallkan Microsoft Office 2021 di 20 komputer lab komputer 1 untuk kebutuhan praktikum mata kuliah Pengantar Teknologi Informasi.',
          category: 'software',
          priority: 'medium',
          status: 'open',
          reporterId: 'usr-003',
          reporterName: 'Siti Rahayu',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        TicketEntity(
          id: 4,
          title: 'Reset password email kampus',
          description:
              'Saya lupa password email kampus (@unair.ac.id). Mohon di-reset agar bisa login kembali ke portal akademik.',
          category: 'account',
          priority: 'high',
          status: 'resolved',
          reporterId: 'usr-004',
          reporterName: 'Ahmad Pratama',
          assigneeId: 'usr-002',
          assigneeName: 'Budi Santoso',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        TicketEntity(
          id: 5,
          title: 'Monitor komputer no 5 tidak menyala',
          description:
              'Monitor di komputer nomor 5 di Lab Jaringan tidak mau menyala. Lampu indikator berkedip orange. Sudah coba ganti kabel power tapi tetap tidak bisa.',
          category: 'hardware',
          priority: 'low',
          status: 'closed',
          reporterId: 'usr-003',
          reporterName: 'Siti Rahayu',
          assigneeId: 'usr-001',
          assigneeName: 'Admin Sistem',
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
          updatedAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
        TicketEntity(
          id: 6,
          title: 'VPN kampus not working',
          description:
              'VPN kampus tidak bisa digunakan untuk akses jurnal dari luar. Error: Connection timed out. Sudah update client VPN ke versi terbaru.',
          category: 'network',
          priority: 'critical',
          status: 'in_progress',
          reporterId: 'usr-004',
          reporterName: 'Ahmad Pratama',
          assigneeId: 'usr-002',
          assigneeName: 'Budi Santoso',
          createdAt: DateTime.now().subtract(const Duration(hours: 8)),
          updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
        TicketEntity(
          id: 7,
          title: 'Request akses ke server development',
          description:
              'Mohon diberikan akses SSH ke server development untuk proyek tugas akhir. IP server: 192.168.1.100.',
          category: 'account',
          priority: 'medium',
          status: 'open',
          reporterId: 'usr-003',
          reporterName: 'Siti Rahayu',
          createdAt: DateTime.now().subtract(const Duration(hours: 12)),
          updatedAt: DateTime.now().subtract(const Duration(hours: 12)),
        ),
        TicketEntity(
          id: 8,
          title: 'Update antivirus di semua PC lab',
          description:
              'Antivirus di PC lab komputer 2 sudah expired. Perlu diupdate lisensi dan database virus untuk keamanan.',
          category: 'software',
          priority: 'high',
          status: 'resolved',
          reporterId: 'usr-004',
          reporterName: 'Ahmad Pratama',
          assigneeId: 'usr-001',
          assigneeName: 'Admin Sistem',
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
          updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];

  // ── Demo Comments ──
  static List<CommentEntity> getCommentsForTicket(int ticketId) {
    if (ticketId == 1) {
      return [
        CommentEntity(
          id: 1,
          ticketId: 1,
          authorId: 'usr-003',
          authorName: 'Siti Rahayu',
          authorRole: 'user',
          body: 'Masalah ini sudah terjadi sejak pagi. Teman-teman saya juga mengalami hal yang sama.',
          createdAt: DateTime.now().subtract(const Duration(hours: 4, minutes: 30)),
        ),
        CommentEntity(
          id: 2,
          ticketId: 1,
          authorId: 'usr-002',
          authorName: 'Budi Santoso',
          authorRole: 'helpdesk',
          body: 'Baik, kami sudah menerima laporan ini. Sedang dilakukan pengecekan pada access point di Gedung A lantai 3. Mohon ditunggu ya.',
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        CommentEntity(
          id: 3,
          ticketId: 1,
          authorId: 'usr-002',
          authorName: 'Budi Santoso',
          authorRole: 'helpdesk',
          body: 'Update: Ditemukan masalah pada konfigurasi RADIUS server. Sedang dalam proses perbaikan.',
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      ];
    }
    if (ticketId == 6) {
      return [
        CommentEntity(
          id: 4,
          ticketId: 6,
          authorId: 'usr-002',
          authorName: 'Budi Santoso',
          authorRole: 'helpdesk',
          body: 'Kami sedang melakukan maintenance pada server VPN. Estimasi selesai dalam 2 jam.',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ];
    }
    return [];
  }

  // ── Demo Stats ──
  static TicketStats get stats => const TicketStats(
        total: 8,
        open: 3,
        inProgress: 2,
        resolved: 2,
        closed: 1,
      );

  // ── Demo Notifications ──
  static List<NotificationEntity> getNotifications(String userId) {
    return [
      NotificationEntity(
        id: 1,
        userId: userId,
        title: 'Tiket #1 sedang diproses',
        body: 'Budi Santoso sedang menangani tiket "Tidak bisa akses WiFi kampus"',
        ticketId: 1,
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      NotificationEntity(
        id: 2,
        userId: userId,
        title: 'Komentar baru di tiket #1',
        body: 'Budi Santoso menambahkan komentar pada tiket Anda',
        ticketId: 1,
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      NotificationEntity(
        id: 3,
        userId: userId,
        title: 'Tiket #4 telah diselesaikan',
        body: 'Tiket "Reset password email kampus" telah diselesaikan',
        ticketId: 4,
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      NotificationEntity(
        id: 4,
        userId: userId,
        title: 'Tiket baru #7 dibuat',
        body: 'Siti Rahayu membuat tiket "Request akses ke server development"',
        ticketId: 7,
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
      NotificationEntity(
        id: 5,
        userId: userId,
        title: 'Tiket #8 telah diselesaikan',
        body: 'Admin Sistem menyelesaikan tiket "Update antivirus di semua PC lab"',
        ticketId: 8,
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 4)),
      ),
    ];
  }

  // ── Demo Ticket Logs ──
  static List<TicketLog> getLogsForTicket(int ticketId) {
    if (ticketId == 1) {
      return [
        TicketLog(
          id: 1,
          ticketId: 1,
          actorId: 'usr-003',
          actorName: 'Siti Rahayu',
          action: 'created',
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        ),
        TicketLog(
          id: 2,
          ticketId: 1,
          actorId: 'usr-001',
          actorName: 'Admin Sistem',
          action: 'assigned',
          newValue: 'Budi Santoso',
          createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        ),
        TicketLog(
          id: 3,
          ticketId: 1,
          actorId: 'usr-002',
          actorName: 'Budi Santoso',
          action: 'status_changed',
          oldValue: 'Baru',
          newValue: 'Diproses',
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        TicketLog(
          id: 4,
          ticketId: 1,
          actorId: 'usr-002',
          actorName: 'Budi Santoso',
          action: 'commented',
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      ];
    }
    return [
      TicketLog(
        id: 10,
        ticketId: ticketId,
        actorId: 'usr-003',
        actorName: 'Siti Rahayu',
        action: 'created',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
  }

  // ── Login Demo ──
  static UserEntity? login(String username, String password) {
    // Demo: any password works
    try {
      return users.firstWhere((u) => u.username == username);
    } catch (_) {
      return null;
    }
  }

  // ── Helpdesk Users (for assigning) ──
  static List<UserEntity> get helpdeskUsers =>
      users.where((u) => u.role == 'helpdesk' || u.role == 'admin').toList();
}
