import 'dart:typed_data';
import '../entities/ticket_entity.dart';
import '../entities/comment_entity.dart';
import '../../../tracking/domain/entities/ticket_log.dart';
import '../../../auth/domain/entities/user_entity.dart';

abstract class TicketRepository {
  Future<List<TicketEntity>> getTickets({int? limit, int? offset});
  Future<TicketEntity?> getTicketById(int id);
  Future<TicketEntity?> createTicket({
    required String title,
    required String description,
    required String category,
    required String priority,
    required String reporterId,
    required String reporterName,
    List<String> attachmentUrls = const [],
  });
  Future<TicketEntity?> updateTicketStatus({
    required int ticketId,
    required String newStatus,
    required String actorId,
    required String actorName,
  });
  Future<TicketEntity?> assignTicket({
    required int ticketId,
    required String assigneeId,
    required String assigneeName,
    required String actorId,
    required String actorName,
  });
  Future<TicketEntity?> acceptTicket({
    required int ticketId,
    required String actorId,
    required String actorName,
  });
  Future<bool> deleteTicket(int ticketId);
  Future<List<CommentEntity>> getCommentsForTicket(int ticketId);
  Future<CommentEntity?> addComment({
    required int ticketId,
    required String authorId,
    required String authorName,
    required String authorRole,
    required String body,
    String? attachmentUrl,
  });
  Future<List<TicketLog>> getLogsForTicket(int ticketId);
  Future<List<UserEntity>> getHelpdeskUsers();
  Future<String?> uploadFile({
    required String bucket,
    required String path,
    required Uint8List fileBytes,
  });
  Stream<List<TicketEntity>> getTicketsStream();
  Stream<List<TicketLog>> getLogsStream(int ticketId);
}
