import '../entities/ticket_entity.dart';
import '../repositories/ticket_repository.dart';

class UpdateTicketStatusUseCase {
  final TicketRepository repository;
  UpdateTicketStatusUseCase(this.repository);

  Future<TicketEntity?> call({
    required int ticketId,
    required String newStatus,
    required String actorId,
    required String actorName,
  }) {
    return repository.updateTicketStatus(
      ticketId: ticketId,
      newStatus: newStatus,
      actorId: actorId,
      actorName: actorName,
    );
  }
}
