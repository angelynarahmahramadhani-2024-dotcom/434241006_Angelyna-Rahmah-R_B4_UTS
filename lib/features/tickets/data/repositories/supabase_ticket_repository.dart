import 'dart:typed_data';
import '../../../../core/services/supabase_service.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../tracking/domain/entities/ticket_log.dart';
import '../../domain/entities/comment_entity.dart';
import '../../domain/entities/ticket_entity.dart';
import '../../domain/repositories/ticket_repository.dart';

class SupabaseTicketRepository implements TicketRepository {
  @override
  Future<List<TicketEntity>> getTickets({int? limit, int? offset}) {
    return SupabaseService.getTickets(limit: limit, offset: offset);
  }

  @override
  Future<TicketEntity?> getTicketById(int id) {
    return SupabaseService.getTicketById(id);
  }

  @override
  Future<TicketEntity?> createTicket({
    required String title,
    required String description,
    required String category,
    required String priority,
    required String reporterId,
    required String reporterName,
    List<String> attachmentUrls = const [],
  }) {
    return SupabaseService.createTicket(
      title: title,
      description: description,
      category: category,
      priority: priority,
      reporterId: reporterId,
      reporterName: reporterName,
      attachmentUrls: attachmentUrls,
    );
  }

  @override
  Future<TicketEntity?> updateTicketStatus({
    required int ticketId,
    required String newStatus,
    required String actorId,
    required String actorName,
  }) {
    return SupabaseService.updateTicketStatus(
      ticketId: ticketId,
      newStatus: newStatus,
      actorId: actorId,
      actorName: actorName,
    );
  }

  @override
  Future<TicketEntity?> assignTicket({
    required int ticketId,
    required String assigneeId,
    required String assigneeName,
    required String actorId,
    required String actorName,
  }) {
    return SupabaseService.assignTicket(
      ticketId: ticketId,
      assigneeId: assigneeId,
      assigneeName: assigneeName,
      actorId: actorId,
      actorName: actorName,
    );
  }

  @override
  Future<TicketEntity?> acceptTicket({
    required int ticketId,
    required String actorId,
    required String actorName,
  }) {
    return SupabaseService.acceptTicket(
      ticketId: ticketId,
      actorId: actorId,
      actorName: actorName,
    );
  }

  @override
  Future<bool> deleteTicket(int ticketId) {
    return SupabaseService.deleteTicket(ticketId);
  }

  @override
  Future<List<CommentEntity>> getCommentsForTicket(int ticketId) {
    return SupabaseService.getCommentsForTicket(ticketId);
  }

  @override
  Future<CommentEntity?> addComment({
    required int ticketId,
    required String authorId,
    required String authorName,
    required String authorRole,
    required String body,
    String? attachmentUrl,
  }) {
    return SupabaseService.addComment(
      ticketId: ticketId,
      authorId: authorId,
      authorName: authorName,
      authorRole: authorRole,
      body: body,
      attachmentUrl: attachmentUrl,
    );
  }

  @override
  Future<List<TicketLog>> getLogsForTicket(int ticketId) {
    return SupabaseService.getLogsForTicket(ticketId);
  }

  @override
  Future<List<UserEntity>> getHelpdeskUsers() {
    return SupabaseService.getHelpdeskUsers();
  }

  @override
  Future<String?> uploadFile({
    required String bucket,
    required String path,
    required Uint8List fileBytes,
  }) {
    return SupabaseService.uploadFile(
      bucket: bucket,
      path: path,
      fileBytes: fileBytes,
    );
  }

  @override
  Stream<List<TicketEntity>> getTicketsStream() {
    return SupabaseService.getTicketsStream();
  }

  @override
  Stream<List<TicketLog>> getLogsStream(int ticketId) {
    return SupabaseService.getLogsStream(ticketId);
  }
}
