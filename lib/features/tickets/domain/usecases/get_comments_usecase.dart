import '../entities/comment_entity.dart';
import '../repositories/ticket_repository.dart';

class GetCommentsUseCase {
  final TicketRepository repository;
  GetCommentsUseCase(this.repository);

  Future<List<CommentEntity>> call(int ticketId) {
    return repository.getCommentsForTicket(ticketId);
  }
}
