import '../entities/ticket_entity.dart';
import '../repositories/ticket_repository.dart';

class AssignTicketUseCase {
  final TicketRepository repository;
  AssignTicketUseCase(this.repository);

  Future<TicketEntity?> call({
    required int ticketId,
    required String assigneeId,
    required String assigneeName,
    required String actorId,
    required String actorName,
  }) {
    return repository.assignTicket(
      ticketId: ticketId,
      assigneeId: assigneeId,
      assigneeName: assigneeName,
      actorId: actorId,
      actorName: actorName,
    );
  }
}
