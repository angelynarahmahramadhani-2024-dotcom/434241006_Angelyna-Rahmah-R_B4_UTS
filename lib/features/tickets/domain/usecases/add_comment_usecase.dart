import '../entities/comment_entity.dart';
import '../repositories/ticket_repository.dart';

class AddCommentUseCase {
  final TicketRepository repository;
  AddCommentUseCase(this.repository);

  Future<CommentEntity?> call({
    required int ticketId,
    required String authorId,
    required String authorName,
    required String authorRole,
    required String body,
    String? attachmentUrl,
  }) {
    return repository.addComment(
      ticketId: ticketId,
      authorId: authorId,
      authorName: authorName,
      authorRole: authorRole,
      body: body,
      attachmentUrl: attachmentUrl,
    );
  }
}
