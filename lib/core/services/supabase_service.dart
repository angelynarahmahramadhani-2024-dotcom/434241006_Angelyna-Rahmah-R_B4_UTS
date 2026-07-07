import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/tickets/domain/entities/ticket_entity.dart';
import '../../features/tickets/domain/entities/comment_entity.dart';
import '../../features/dashboard/domain/entities/ticket_stats.dart';
import '../../features/notifications/domain/entities/notification_entity.dart';
import '../../features/tracking/domain/entities/ticket_log.dart';

/// Service untuk koneksi ke Supabase REST API + Auth + Storage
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
      isActive: map['is_active'] as bool? ?? true,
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
  //  AUTH API (Supabase Auth)
  // ═══════════════════════════════════════════════════════════

  /// Login: Supabase Auth signInWithPassword
  /// Mendukung login via email ATAU username
  static Future<UserEntity?> login(String emailOrUsername, String password) async {
    try {
      String email = emailOrUsername;

      // Jika bukan format email, lookup email berdasarkan username via RPC
      if (!emailOrUsername.contains('@')) {
        final emailResult = await _client.rpc(
          'get_email_by_username',
          params: {'p_username': emailOrUsername},
        );
        if (emailResult == null) return null;
        email = emailResult as String;
      }

      // Sign in dengan Supabase Auth
      final authResponse = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (authResponse.user == null) return null;

      // Ambil profil user dari tabel users
      final user = await getUserProfile(authResponse.user!.id);

      // Cek apakah akun aktif
      if (user == null || !user.isActive) {
        await _client.auth.signOut();
        return null;
      }

      return user;
    } catch (e) {
      debugPrint('❌ LOGIN ERROR: $e');
      return null;
    }
  }

  /// Register: Supabase Auth signUp + simpan profil ke tabel users
  static Future<UserEntity?> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      // Sign up dengan Supabase Auth
      final authResponse = await _client.auth.signUp(
        email: email,
        password: password,
      );

      if (authResponse.user == null) return null;

      // Simpan profil ke tabel users (id = auth user id)
      final response = await _client.from('users').insert({
        'id': authResponse.user!.id,
        'username': username,
        'full_name': fullName,
        'email': email,
        'role': 'user',
      }).select().single();

      return _mapToUser(response);
    } catch (e) {
      debugPrint('❌ REGISTER ERROR: $e');
      return null;
    }
  }

  /// Reset Password: kirim email reset via Supabase Auth
  static Future<bool> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Logout: Supabase Auth signOut
  static Future<void> logout() async {
    try {
      await _client.auth.signOut();
    } catch (_) {}
  }

  /// Cek session saat ini dan ambil profil user
  static Future<UserEntity?> getCurrentUser() async {
    try {
      final session = _client.auth.currentSession;
      if (session == null) return null;
      return getUserProfile(session.user.id);
    } catch (e) {
      return null;
    }
  }

  /// Ambil profil user berdasarkan auth UID
  static Future<UserEntity?> getUserProfile(String uid) async {
    try {
      final response = await _client
          .from('users')
          .select()
          .eq('id', uid)
          .maybeSingle();

      if (response == null) return null;
      return _mapToUser(response);
    } catch (e) {
      return null;
    }
  }

  /// Mendapatkan daftar user helpdesk (untuk assign tiket)
  static Future<List<UserEntity>> getHelpdeskUsers() async {
    try {
      final response = await _client
          .from('users')
          .select()
          .eq('role', 'helpdesk')
          .eq('is_active', true)
          .order('full_name');

      return (response as List).map((e) => _mapToUser(e)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Mendapatkan semua user (untuk admin user management)
  static Future<List<UserEntity>> getAllUsers() async {
    try {
      final response = await _client
          .from('users')
          .select()
          .order('created_at', ascending: false);

      return (response as List).map((e) => _mapToUser(e)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Update role user (admin only)
  static Future<bool> updateUserRole(String userId, String newRole) async {
    try {
      await _client
          .from('users')
          .update({'role': newRole})
          .eq('id', userId);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Toggle status aktif user (admin only, soft-delete)
  static Future<bool> toggleUserActive(String userId, bool isActive) async {
    try {
      await _client
          .from('users')
          .update({'is_active': isActive})
          .eq('id', userId);
      return true;
    } catch (e) {
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  FILE UPLOAD (Supabase Storage)
  // ═══════════════════════════════════════════════════════════

  /// Upload file ke Supabase Storage, return public URL
  static Future<String?> uploadFile({
    required String bucket,
    required String path,
    required Uint8List fileBytes,
  }) async {
    try {
      await _client.storage.from(bucket).uploadBinary(path, fileBytes);
      return _client.storage.from(bucket).getPublicUrl(path);
    } catch (e) {
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  TICKET API
  // ═══════════════════════════════════════════════════════════

  /// Mendapatkan semua tiket (urut terbaru, dengan pagination opsional)
  static Future<List<TicketEntity>> getTickets({int? limit, int? offset}) async {
    try {
      final query = _client
          .from('tickets')
          .select()
          .order('created_at', ascending: false);

      final List response;
      if (limit != null) {
        final from = offset ?? 0;
        response = await query.range(from, from + limit - 1);
      } else {
        response = await query;
      }

      return response.map((e) => _mapToTicket(e as Map<String, dynamic>)).toList();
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
  /// Admin menerima/membuka tiket (OPEN → ASSIGNED)
  static Future<TicketEntity?> acceptTicket({
    required int ticketId,
    required String actorId,
    required String actorName,
  }) async {
    try {
      final oldTicket = await getTicketById(ticketId);
      if (oldTicket == null) return null;

      // Hanya bisa menerima tiket berstatus 'open'
      if (oldTicket.status != 'open') return oldTicket;

      final response = await _client.from('tickets').update({
        'status': 'assigned',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', ticketId).select().single();

      final updated = _mapToTicket(response);

      // Log status_changed: Baru → Ditugaskan
      await addLog(
        ticketId: ticketId,
        actorId: actorId,
        actorName: actorName,
        action: 'status_changed',
        oldValue: oldTicket.statusLabel,
        newValue: updated.statusLabel,
      );

      // Notifikasi ke reporter
      await _addNotification(
        userId: oldTicket.reporterId,
        title: 'Tiket #$ticketId diterima',
        body: '$actorName telah menerima tiket Anda',
        ticketId: ticketId,
      );

      return updated;
    } catch (e) {
      return null;
    }
  }

  /// PATCH /rest/v1/tickets?id=eq.{ticketId}
  /// Assign tiket ke petugas helpdesk (ASSIGNED → IN_PROGRESS)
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
        'status': 'in_progress',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', ticketId).select().single();

      final updated = _mapToTicket(response);

      // Log 1: assigned (siapa yang ditugaskan)
      await addLog(
        ticketId: ticketId,
        actorId: actorId,
        actorName: actorName,
        action: 'assigned',
        newValue: assigneeName,
      );

      // Log 2: status_changed (Ditugaskan → Diproses)
      await addLog(
        ticketId: ticketId,
        actorId: actorId,
        actorName: actorName,
        action: 'status_changed',
        oldValue: oldTicket.statusLabel,
        newValue: updated.statusLabel,
      );

      // Notifikasi ke reporter
      await _addNotification(
        userId: oldTicket.reporterId,
        title: 'Tiket #$ticketId ditugaskan',
        body: '$actorName menugaskan tiket ke $assigneeName',
        ticketId: ticketId,
      );

      // Notifikasi ke assignee (helpdesk)
      await _addNotification(
        userId: assigneeId,
        title: 'Tiket baru ditugaskan',
        body: 'Anda telah ditugaskan untuk tiket #$ticketId: "${oldTicket.title}".',
        ticketId: ticketId,
      );

      return updated;
    } catch (e) {
      return null;
    }
  }

  /// DELETE /rest/v1/tickets?id=eq.{ticketId}
  /// Hapus tiket (admin only)
  static Future<bool> deleteTicket(int ticketId) async {
    try {
      // Hapus data terkait terlebih dahulu
      await _client.from('comments').delete().eq('ticket_id', ticketId);
      await _client.from('ticket_logs').delete().eq('ticket_id', ticketId);
      await _client.from('notifications').delete().eq('ticket_id', ticketId);
      // Hapus tiket
      await _client.from('tickets').delete().eq('id', ticketId);
      return true;
    } catch (e) {
      return false;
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

  /// Mendapatkan stream notifikasi realtime (limit 50 terbaru)
  static Stream<List<NotificationEntity>> getNotificationsStream(String userId) {
    return _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(50)
        .map((list) => list.map((e) => _mapToNotification(e)).toList());
  }

  /// Mendapatkan notifikasi (dengan pagination opsional)
  static Future<List<NotificationEntity>> getNotifications(String userId, {int? limit, int? offset}) async {
    try {
      final query = _client
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final List response;
      if (limit != null) {
        final from = offset ?? 0;
        response = await query.range(from, from + limit - 1);
      } else {
        response = await query;
      }

      return response.map((e) => _mapToNotification(e as Map<String, dynamic>)).toList();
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

  /// Menghitung statistik tiket (dengan filter role opsional)
  static Future<TicketStats> getStats({String? userId, String? role}) async {
    try {
      var query = _client.from('tickets').select('status, reporter_id, assignee_id');

      // Filter berdasarkan role
      if (role == 'user' && userId != null) {
        query = query.eq('reporter_id', userId);
      } else if (role == 'helpdesk' && userId != null) {
        query = query.eq('assignee_id', userId);
      }
      // Admin: tidak ada filter (lihat semua)

      final list = await query as List;

      return TicketStats(
        total: list.length,
        open: list.where((t) => t['status'] == 'open').length,
        assigned: list.where((t) => t['status'] == 'assigned').length,
        inProgress: list.where((t) => t['status'] == 'in_progress').length,
        closed: list.where((t) => t['status'] == 'closed').length,
      );
    } catch (e) {
      return const TicketStats(
        total: 0,
        open: 0,
        assigned: 0,
        inProgress: 0,
        closed: 0,
      );
    }
  }

  /// Mendapatkan stream tiket realtime
  static Stream<List<TicketEntity>> getTicketsStream() {
    return _client
        .from('tickets')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((list) => list.map((e) => _mapToTicket(e)).toList());
  }

  /// Mendapatkan stream log realtime untuk tiket tertentu
  static Stream<List<TicketLog>> getLogsStream(int ticketId) {
    return _client
        .from('ticket_logs')
        .stream(primaryKey: ['id'])
        .eq('ticket_id', ticketId)
        .order('created_at', ascending: true)
        .map((list) => list.map((e) => _mapToLog(e)).toList());
  }
}
