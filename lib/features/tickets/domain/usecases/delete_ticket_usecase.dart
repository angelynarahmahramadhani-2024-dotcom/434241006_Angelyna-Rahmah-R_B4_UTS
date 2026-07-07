import '../repositories/ticket_repository.dart';

class DeleteTicketUseCase {
  final TicketRepository repository;
  DeleteTicketUseCase(this.repository);

  Future<bool> call(int ticketId) {
    return repository.deleteTicket(ticketId);
  }
}
