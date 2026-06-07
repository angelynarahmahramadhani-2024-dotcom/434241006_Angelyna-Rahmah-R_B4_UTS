import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/tickets/domain/entities/ticket_entity.dart';
import '../../features/tickets/domain/entities/comment_entity.dart';
import '../../features/dashboard/domain/entities/ticket_stats.dart';
import '../../features/notifications/domain/entities/notification_entity.dart';
import '../../features/tracking/domain/entities/ticket_log.dart';

/// Service untuk koneksi ke Supabase REST API
class SupabaseService {
  static SupabaseClient get _client => Supabase.instance.client;

  // ═══════════════════════════════════════════════════════════
  //  HELPER: Convert Map → Entity
  // ═══════════════════════════════════════════════════════════

  static UserEntity _mapToUser(Map<String, dynamic> map) {
    return UserEntity(
      id: map['id'] as String,
      username: map['username'] as String,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      role: map['role'] as String,
      avatarUrl: map['avatar_url'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  static TicketEntity _mapToTicket(Map<String, dynamic> map) {
    return TicketEntity(
      id: map['id'] as int,
      title: map['title'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      priority: map['priority'] as String,
      status: map['status'] as String,
      reporterId: map['reporter_id'] as String,
      reporterName: map['reporter_name'] as String?,
      assigneeId: map['assignee_id'] as String?,
      assigneeName: map['assignee_name'] as String?,
      attachmentUrls: (map['attachment_urls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  static CommentEntity _mapToComment(Map<String, dynamic> map) {
    return CommentEntity(
      id: map['id'] as int,
      ticketId: map['ticket_id'] as int,
      authorId: map['author_id'] as String,
      authorName: map['author_name'] as String,
      authorRole: map['author_role'] as String?,
      body: map['body'] as String,
      attachmentUrl: map['attachment_url'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  static NotificationEntity _mapToNotification(Map<String, dynamic> map) {
    return NotificationEntity(
      id: map['id'] as int,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      ticketId: map['ticket_id'] as int?,
      isRead: map['is_read'] as bool,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  static TicketLog _mapToLog(Map<String, dynamic> map) {
    return TicketLog(
      id: map['id'] as int,
      ticketId: map['ticket_id'] as int,
      actorId: map['actor_id'] as String,
      actorName: map['actor_name'] as String,
      action: map['action'] as String,
      oldValue: map['old_value'] as String?,
      newValue: map['new_value'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  AUTH API
  // ═══════════════════════════════════════════════════════════

  /// POST /rest/v1/users?select=*&username=eq.{username}
  /// Login: cari user berdasarkan username dan password
  static Future<UserEntity?> login(String username, String password) async {
    try {
      final response = await _client
          .from('users')
          .select()
          .eq('username', username)
          .eq('password', password)
          .maybeSingle();

      if (response == null) return null;
      return _mapToUser(response);
    } catch (e) {
      return null;
    }
  }

  /// POST /rest/v1/users
  /// Register: buat user baru
  static Future<UserEntity?> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.from('users').insert({
        'username': username,
        'full_name': fullName,
        'email': email,
        'password': password,
        'role': 'user',
      }).select().single();

      return _mapToUser(response);
    } catch (e) {
      return null;
    }
  }

  /// GET /rest/v1/users?select=*&role=in.(admin,helpdesk)
  /// Mendapatkan daftar user helpdesk/admin (untuk assign tiket)
  static Future<List<UserEntity>> getHelpdeskUsers() async {
    try {
      final response = await _client
          .from('users')
          .select()
          .inFilter('role', ['admin', 'helpdesk'])
          .order('full_name');

      return (response as List).map((e) => _mapToUser(e)).toList();
    } catch (e) {
      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  TICKET API
  // ═══════════════════════════════════════════════════════════

  /// GET /rest/v1/tickets?select=*&order=created_at.desc
  /// Mendapatkan semua tiket (urut terbaru)
  static Future<List<TicketEntity>> getTickets() async {
    try {
      final response = await _client
          .from('tickets')
          .select()
          .order('created_at', ascending: false);

      return (response as List).map((e) => _mapToTicket(e)).toList();
    } catch (e) {
      return [];
    }
  }

  /// GET /rest/v1/tickets?select=*&id=eq.{id}
  /// Mendapatkan detail tiket berdasarkan ID
  static Future<TicketEntity?> getTicketById(int id) async {
    try {
      final response = await _client
          .from('tickets')
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      return _mapToTicket(response);
    } catch (e) {
      return null;
    }
  }

  /// POST /rest/v1/tickets
  /// Membuat tiket baru
  static Future<TicketEntity?> createTicket({
    required String title,
    required String description,
    required String category,
    required String priority,
    required String reporterId,
    required String reporterName,
    List<String> attachmentUrls = const [],
  }) async {
    try {
      final response = await _client.from('tickets').insert({
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
        'status': 'open',
        'reporter_id': reporterId,
        'reporter_name': reporterName,
        'attachment_urls': attachmentUrls,
      }).select().single();

      final ticket = _mapToTicket(response);

      // Tambah log 'created'
      await addLog(
        ticketId: ticket.id,
        actorId: reporterId,
        actorName: reporterName,
        action: 'created',
      );

      return ticket;
    } catch (e) {
      return null;
    }
  }

  /// PATCH /rest/v1/tickets?id=eq.{ticketId}
  /// Update status tiket
  static Future<TicketEntity?> updateTicketStatus({
    required int ticketId,
    required String newStatus,
    required String actorId,
    required String actorName,
  }) async {
    try {
      // Ambil data lama untuk log
      final oldTicket = await getTicketById(ticketId);
      if (oldTicket == null) return null;

      final response = await _client.from('tickets').update({
        'status': newStatus,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', ticketId).select().single();

      final updated = _mapToTicket(response);

      // Tambah log
      await addLog(
        ticketId: ticketId,
        actorId: actorId,
        actorName: actorName,
        action: 'status_changed',
        oldValue: oldTicket.statusLabel,
        newValue: updated.statusLabel,
      );

      // Tambah notifikasi ke reporter
      await _addNotification(
        userId: oldTicket.reporterId,
        title: 'Status tiket #$ticketId diubah',
        body: '$actorName mengubah status menjadi "${updated.statusLabel}"',
        ticketId: ticketId,
      );

      return updated;
    } catch (e) {
      return null;
    }
  }

  /// PATCH /rest/v1/tickets?id=eq.{ticketId}
  /// Assign tiket ke petugas
  static Future<TicketEntity?> assignTicket({
    required int ticketId,
    required String assigneeId,
    required String assigneeName,
    required String actorId,
    required String actorName,
  }) async {
    try {
      final oldTicket = await getTicketById(ticketId);
      if (oldTicket == null) return null;

      final response = await _client.from('tickets').update({
        'assignee_id': assigneeId,
        'assignee_name': assigneeName,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', ticketId).select().single();

      final updated = _mapToTicket(response);

      // Tambah log
      await addLog(
        ticketId: ticketId,
        actorId: actorId,
        actorName: actorName,
        action: 'assigned',
        newValue: assigneeName,
      );

      // Tambah notifikasi ke reporter
      await _addNotification(
        userId: oldTicket.reporterId,
        title: 'Tiket #$ticketId ditugaskan',
        body: '$actorName menugaskan tiket ke $assigneeName',
        ticketId: ticketId,
      );

      return updated;
    } catch (e) {
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  COMMENT API
  // ═══════════════════════════════════════════════════════════

  /// GET /rest/v1/comments?select=*&ticket_id=eq.{ticketId}&order=created_at.asc
  /// Mendapatkan komentar untuk tiket tertentu
  static Future<List<CommentEntity>> getCommentsForTicket(int ticketId) async {
    try {
      final response = await _client
          .from('comments')
          .select()
          .eq('ticket_id', ticketId)
          .order('created_at', ascending: true);

      return (response as List).map((e) => _mapToComment(e)).toList();
    } catch (e) {
      return [];
    }
  }

  /// POST /rest/v1/comments
  /// Menambahkan komentar pada tiket
  static Future<CommentEntity?> addComment({
    required int ticketId,
    required String authorId,
    required String authorName,
    required String authorRole,
    required String body,
    String? attachmentUrl,
  }) async {
    try {
      final response = await _client.from('comments').insert({
        'ticket_id': ticketId,
        'author_id': authorId,
        'author_name': authorName,
        'author_role': authorRole,
        'body': body,
        'attachment_url': attachmentUrl,
      }).select().single();

      // Tambah log
      await addLog(
        ticketId: ticketId,
        actorId: authorId,
        actorName: authorName,
        action: 'commented',
      );

      // Notifikasi ke reporter (jika bukan reporter yang komentar)
      final ticket = await getTicketById(ticketId);
      if (ticket != null && ticket.reporterId != authorId) {
        await _addNotification(
          userId: ticket.reporterId,
          title: 'Komentar baru di tiket #$ticketId',
          body: '$authorName menambahkan komentar',
          ticketId: ticketId,
        );
      }

      return _mapToComment(response);
    } catch (e) {
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  NOTIFICATION API
  // ═══════════════════════════════════════════════════════════

  /// GET /rest/v1/notifications?select=*&user_id=eq.{userId}&order=created_at.desc
  /// Mendapatkan notifikasi untuk user tertentu
  static Future<List<NotificationEntity>> getNotifications(String userId) async {
    try {
      final response = await _client
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List).map((e) => _mapToNotification(e)).toList();
    } catch (e) {
      return [];
    }
  }

  /// PATCH /rest/v1/notifications?id=eq.{id}
  /// Tandai notifikasi sebagai sudah dibaca
  static Future<void> markNotificationRead(int notifId) async {
    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notifId);
    } catch (_) {}
  }

  /// PATCH /rest/v1/notifications?user_id=eq.{userId}
  /// Tandai semua notifikasi sebagai sudah dibaca
  static Future<void> markAllNotificationsRead(String userId) async {
    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);
    } catch (_) {}
  }

  /// POST /rest/v1/notifications (internal)
  /// Menambahkan notifikasi
  static Future<void> _addNotification({
    required String userId,
    required String title,
    required String body,
    int? ticketId,
  }) async {
    try {
      await _client.from('notifications').insert({
        'user_id': userId,
        'title': title,
        'body': body,
        'ticket_id': ticketId,
        'is_read': false,
      });
    } catch (_) {}
  }

  // ═══════════════════════════════════════════════════════════
  //  TRACKING / LOG API
  // ═══════════════════════════════════════════════════════════

  /// GET /rest/v1/ticket_logs?select=*&ticket_id=eq.{ticketId}&order=created_at.asc
  /// Mendapatkan riwayat log untuk tiket tertentu
  static Future<List<TicketLog>> getLogsForTicket(int ticketId) async {
    try {
      final response = await _client
          .from('ticket_logs')
          .select()
          .eq('ticket_id', ticketId)
          .order('created_at', ascending: true);

      return (response as List).map((e) => _mapToLog(e)).toList();
    } catch (e) {
      return [];
    }
  }

  /// POST /rest/v1/ticket_logs
  /// Menambahkan log/riwayat pada tiket
  static Future<TicketLog?> addLog({
    required int ticketId,
    required String actorId,
    required String actorName,
    required String action,
    String? oldValue,
    String? newValue,
  }) async {
    try {
      final response = await _client.from('ticket_logs').insert({
        'ticket_id': ticketId,
        'actor_id': actorId,
        'actor_name': actorName,
        'action': action,
        'old_value': oldValue,
        'new_value': newValue,
      }).select().single();

      return _mapToLog(response);
    } catch (e) {
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  DASHBOARD / STATISTICS API
  // ═══════════════════════════════════════════════════════════

  /// GET /rest/v1/tickets?select=status
  /// Menghitung statistik tiket
  static Future<TicketStats> getStats() async {
    try {
      final response = await _client.from('tickets').select('status');
      final list = response as List;

      return TicketStats(
        total: list.length,
        open: list.where((t) => t['status'] == 'open').length,
        inProgress: list.where((t) => t['status'] == 'in_progress').length,
        resolved: list.where((t) => t['status'] == 'resolved').length,
        closed: list.where((t) => t['status'] == 'closed').length,
      );
    } catch (e) {
      return const TicketStats(
        total: 0,
        open: 0,
        inProgress: 0,
        resolved: 0,
        closed: 0,
      );
    }
  }
}
