import '../../../tracking/domain/entities/ticket_log.dart';
import '../repositories/ticket_repository.dart';

class GetLogsStreamUseCase {
  final TicketRepository repository;
  GetLogsStreamUseCase(this.repository);

  Stream<List<TicketLog>> call(int ticketId) {
    return repository.getLogsStream(ticketId);
  }
}
