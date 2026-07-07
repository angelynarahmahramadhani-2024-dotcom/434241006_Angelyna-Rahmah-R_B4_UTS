import '../../../tracking/domain/entities/ticket_log.dart';
import '../repositories/ticket_repository.dart';

class GetLogsUseCase {
  final TicketRepository repository;
  GetLogsUseCase(this.repository);

  Future<List<TicketLog>> call(int ticketId) {
    return repository.getLogsForTicket(ticketId);
  }
}
