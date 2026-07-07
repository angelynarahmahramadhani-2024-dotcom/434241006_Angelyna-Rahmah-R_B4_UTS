import '../entities/ticket_entity.dart';
import '../repositories/ticket_repository.dart';

class AcceptTicketUseCase {
  final TicketRepository repository;
  AcceptTicketUseCase(this.repository);

  Future<TicketEntity?> call({
    required int ticketId,
    required String actorId,
    required String actorName,
  }) {
    return repository.acceptTicket(
      ticketId: ticketId,
      actorId: actorId,
      actorName: actorName,
    );
  }
}
