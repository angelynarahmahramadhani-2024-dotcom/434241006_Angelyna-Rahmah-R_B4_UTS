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

  // ── Counter untuk ID auto-increment ──
  static int _nextTicketId = 9;
  static int _nextCommentId = 10;
  static int _nextLogId = 20;
  static int _nextNotifId = 10;

  // ── Demo Tickets (mutable list) ──
  static final List<TicketEntity> _tickets = [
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

  /// Getter untuk akses tiket
  static List<TicketEntity> get tickets => _tickets;

  // ── Demo Comments (mutable map) ──
  static final Map<int, List<CommentEntity>> _comments = {
    1: [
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
    ],
    6: [
      CommentEntity(
        id: 4,
        ticketId: 6,
        authorId: 'usr-002',
        authorName: 'Budi Santoso',
        authorRole: 'helpdesk',
        body: 'Kami sedang melakukan maintenance pada server VPN. Estimasi selesai dalam 2 jam.',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ],
  };

  // ── Demo Ticket Logs (mutable map) ──
  static final Map<int, List<TicketLog>> _logs = {
    1: [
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
    ],
  };

  // ── Demo Notifications (mutable map) ──
  static final Map<String, List<NotificationEntity>> _notifications = {};

  // ═══════════════════════════════════════════════
  //  READ METHODS
  // ═══════════════════════════════════════════════

  static List<CommentEntity> getCommentsForTicket(int ticketId) {
    return _comments[ticketId] ?? [];
  }

  static List<TicketLog> getLogsForTicket(int ticketId) {
    return _logs[ticketId] ?? [
      TicketLog(
        id: _nextLogId++,
        ticketId: ticketId,
        actorId: 'usr-003',
        actorName: 'Siti Rahayu',
        action: 'created',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
  }

  static TicketStats get stats {
    return TicketStats(
      total: _tickets.length,
      open: _tickets.where((t) => t.status == 'open').length,
      inProgress: _tickets.where((t) => t.status == 'in_progress').length,
      resolved: _tickets.where((t) => t.status == 'resolved').length,
      closed: _tickets.where((t) => t.status == 'closed').length,
    );
  }

  static List<NotificationEntity> getNotifications(String userId) {
    // Kembalikan notifikasi yang sudah ada, atau buat default
    if (_notifications.containsKey(userId)) {
      return _notifications[userId]!;
    }
    // Default notifications
    _notifications[userId] = [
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
    return _notifications[userId]!;
  }

  // ═══════════════════════════════════════════════
  //  WRITE METHODS (CREATE / UPDATE)
  // ═══════════════════════════════════════════════

  /// Membuat tiket baru
  static TicketEntity createTicket({
    required String title,
    required String description,
    required String category,
    required String priority,
    required String reporterId,
    required String reporterName,
    List<String> attachmentUrls = const [],
  }) {
    final ticket = TicketEntity(
      id: _nextTicketId++,
      title: title,
      description: description,
      category: category,
      priority: priority,
      status: 'open',
      reporterId: reporterId,
      reporterName: reporterName,
      attachmentUrls: attachmentUrls,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _tickets.insert(0, ticket); // Tambah di awal list

    // Tambah log 'created'
    addLog(
      ticketId: ticket.id,
      actorId: reporterId,
      actorName: reporterName,
      action: 'created',
    );

    return ticket;
  }

  /// Update status tiket
  static TicketEntity? updateTicketStatus({
    required int ticketId,
    required String newStatus,
    required String actorId,
    required String actorName,
  }) {
    final index = _tickets.indexWhere((t) => t.id == ticketId);
    if (index == -1) return null;

    final old = _tickets[index];
    final updated = TicketEntity(
      id: old.id,
      title: old.title,
      description: old.description,
      category: old.category,
      priority: old.priority,
      status: newStatus,
      reporterId: old.reporterId,
      reporterName: old.reporterName,
      assigneeId: old.assigneeId,
      assigneeName: old.assigneeName,
      attachmentUrls: old.attachmentUrls,
      createdAt: old.createdAt,
      updatedAt: DateTime.now(),
    );
    _tickets[index] = updated;

    // Tambah log
    addLog(
      ticketId: ticketId,
      actorId: actorId,
      actorName: actorName,
      action: 'status_changed',
      oldValue: old.statusLabel,
      newValue: updated.statusLabel,
    );

    // Tambah notifikasi ke reporter
    _addNotification(
      userId: old.reporterId,
      title: 'Status tiket #$ticketId diubah',
      body: '$actorName mengubah status menjadi "${updated.statusLabel}"',
      ticketId: ticketId,
    );

    return updated;
  }

  /// Assign tiket ke petugas
  static TicketEntity? assignTicket({
    required int ticketId,
    required String assigneeId,
    required String assigneeName,
    required String actorId,
    required String actorName,
  }) {
    final index = _tickets.indexWhere((t) => t.id == ticketId);
    if (index == -1) return null;

    final old = _tickets[index];
    final updated = TicketEntity(
      id: old.id,
      title: old.title,
      description: old.description,
      category: old.category,
      priority: old.priority,
      status: old.status,
      reporterId: old.reporterId,
      reporterName: old.reporterName,
      assigneeId: assigneeId,
      assigneeName: assigneeName,
      attachmentUrls: old.attachmentUrls,
      createdAt: old.createdAt,
      updatedAt: DateTime.now(),
    );
    _tickets[index] = updated;

    // Tambah log
    addLog(
      ticketId: ticketId,
      actorId: actorId,
      actorName: actorName,
      action: 'assigned',
      newValue: assigneeName,
    );

    // Tambah notifikasi ke reporter
    _addNotification(
      userId: old.reporterId,
      title: 'Tiket #$ticketId ditugaskan',
      body: '$actorName menugaskan tiket ke $assigneeName',
      ticketId: ticketId,
    );

    return updated;
  }

  /// Tambah komentar ke tiket
  static CommentEntity addComment({
    required int ticketId,
    required String authorId,
    required String authorName,
    required String authorRole,
    required String body,
    String? attachmentUrl,
  }) {
    final comment = CommentEntity(
      id: _nextCommentId++,
      ticketId: ticketId,
      authorId: authorId,
      authorName: authorName,
      authorRole: authorRole,
      body: body,
      attachmentUrl: attachmentUrl,
      createdAt: DateTime.now(),
    );
    _comments.putIfAbsent(ticketId, () => []);
    _comments[ticketId]!.add(comment);

    // Tambah log
    addLog(
      ticketId: ticketId,
      actorId: authorId,
      actorName: authorName,
      action: 'commented',
    );

    // Notifikasi ke reporter (jika bukan reporter yang komentar)
    final ticket = _tickets.firstWhere((t) => t.id == ticketId, orElse: () => _tickets.first);
    if (ticket.reporterId != authorId) {
      _addNotification(
        userId: ticket.reporterId,
        title: 'Komentar baru di tiket #$ticketId',
        body: '$authorName menambahkan komentar',
        ticketId: ticketId,
      );
    }

    return comment;
  }

  /// Tambah log ke tiket
  static TicketLog addLog({
    required int ticketId,
    required String actorId,
    required String actorName,
    required String action,
    String? oldValue,
    String? newValue,
  }) {
    final log = TicketLog(
      id: _nextLogId++,
      ticketId: ticketId,
      actorId: actorId,
      actorName: actorName,
      action: action,
      oldValue: oldValue,
      newValue: newValue,
      createdAt: DateTime.now(),
    );
    _logs.putIfAbsent(ticketId, () => []);
    _logs[ticketId]!.add(log);
    return log;
  }

  /// Tambah notifikasi (internal)
  static void _addNotification({
    required String userId,
    required String title,
    required String body,
    int? ticketId,
  }) {
    _notifications.putIfAbsent(userId, () => []);
    _notifications[userId]!.insert(0, NotificationEntity(
      id: _nextNotifId++,
      userId: userId,
      title: title,
      body: body,
      ticketId: ticketId,
      isRead: false,
      createdAt: DateTime.now(),
    ));
  }

  /// Get tiket berdasarkan ID
  static TicketEntity? getTicketById(int id) {
    try {
      return _tickets.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  // ═══════════════════════════════════════════════
  //  AUTH
  // ═══════════════════════════════════════════════

  /// Login Demo
  static UserEntity? login(String username, String password) {
    // Demo: any password works
    try {
      return users.firstWhere((u) => u.username == username);
    } catch (_) {
      return null;
    }
  }

  /// Helpdesk Users (for assigning)
  static List<UserEntity> get helpdeskUsers =>
      users.where((u) => u.role == 'helpdesk' || u.role == 'admin').toList();
}
